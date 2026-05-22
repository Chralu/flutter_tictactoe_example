import 'dart:async';
import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:nostr/nostr.dart';
import 'package:tictactoe/core/core.dart';
import 'package:tictactoe/core/infrastructure/errors/guard.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

final logger = Logger('repository.nostr_game');

extension _DateTimeX on DateTime {
  int serialize() => millisecondsSinceEpoch ~/ 1000;
}

typedef NostrRoom = ({String id, String pubKey});

// Custom WebSocket wrapper for simplicity
class NostrWebSocket {
  NostrWebSocket(this.url);
  final String url;
  WebSocketChannel? _channel;
  Stream<dynamic>? _stream;

  Future<(WebSocketChannel, Stream<dynamic>)> _ready() async {
    if (_channel == null) {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _stream = _channel!.stream.asBroadcastStream();
      unawaited(
        _channel?.sink.done.then((_) {
          _channel = null;
          _stream = null;
        }),
      );
    }
    await _channel?.ready;
    return (_channel!, _stream!);
  }

  Future<void> _send(String message) async {
    final (channel, _) = await _ready();
    channel.sink.add(message);
  }

  Stream<dynamic> _response(String eventId) async* {
    final (_, stream) = await _ready();
    await for (final message in stream) {
      final data = jsonDecode(message.toString()) as List<dynamic>;
      if (data[1].toString() == eventId) {
        yield data[2];
      }
    }
  }

  /// Sends an Event and listens for the relay status response.
  Future<void> send(Event event) async {
    unawaited(
      _response(
            event.id,
          ).first
          .timeout(const Duration(seconds: 10))
          .then((response) => logger.info('> Response: $response')),
    );

    await _send(event.serialize());
  }

  Stream<Event> _storedEventsSubstream(String subId) async* {
    final (_, stream) = await _ready();
    await for (final message in stream) {
      try {
        final data = jsonDecode(message.toString()) as List<dynamic>;
        if (data[0] == 'EVENT' && data[1].toString() == subId) {
          final eventData = data[2] as Map<String, dynamic>?;
          if (eventData != null) {
            yield Event.fromJson(eventData);
          }
        }
        if (data[0] == 'EOSE' && data[1].toString() == subId) {
          break;
        }
        logger.info('> $message');
      } on FormatException catch (e, stack) {
        logger.warning('>! Unable to read event', e, stack);
        // Ignore parsing errors
      }
    }
  }

  /// Fetches all the stored events matching [request].
  Future<Iterable<Event>> getStoredEvents(Request request) async {
    final events = <Event>[];
    final subscription = _storedEventsSubstream(
      request.subscriptionId,
    ).listen(events.add);

    // Send the subscription request
    await _send(request.serialize());

    await subscription.asFuture<void>();
    await subscription.cancel();
    return events;
  }

  /// Listens to events matching [request].
  Stream<Event> listenEvents(Request request) async* {
    final (_, stream) = await _ready();

    await _send(request.serialize());

    await for (final message in stream) {
      try {
        final data = jsonDecode(message.toString()) as List<dynamic>;
        if (data[0] == 'EVENT' &&
            data[1].toString() == request.subscriptionId) {
          final eventData = data[2] as Map<String, dynamic>?;
          if (eventData != null) {
            yield Event.fromJson(eventData);
          }
        }
      } on FormatException catch (e, stack) {
        logger.warning('>! Unable to read event', e, stack);
        // Ignore parsing errors
      }
    }
  }

  Future<void> close() async {
    await _channel?.sink.close();
  }
}

/// Implementation of [NetworkGameRepository] that interacts with the Nostr network.
class NostrGameRepositoryImpl
    implements NetworkGameRepository<NostrRoom, String> {
  NostrGameRepositoryImpl({
    required String relayUrl,
    required String pubKey,
    required String privKey,
  }) : _relayUrl = relayUrl,
       _pubKey = pubKey,
       _privKey = privKey,
       _socket = NostrWebSocket(relayUrl);
  final String _relayUrl;
  final String _pubKey;
  final String _privKey;

  /// A game room (event 30312) previously created by an administrator
  static NostrRoom lobby = (
    id: 'tic-tac-toe-lounge',
    pubKey: '19400cb24e033eac03e04cee5bb6a02bb70d5d477e0036783a25599d5cc3b66a',
  );

  final NostrWebSocket _socket;

  @override
  Future<void> joinLobby() => guard(
    () async {
      logger.info('Joining lobby');
      // Signal presence in the room (kind: 10312)
      final event = Event.from(
        kind: 10312,
        tags: [
          ['a', '30312:${lobby.pubKey}:${lobby.id}', _relayUrl],
          ['hand', '1'],
        ],
        content: '',
        privkey: _privKey,
      );

      await _socket.send(event);
    },
    () => 'Unable to join lobby',
  );

  @override
  Future<void> leaveLobby() => guard(
    () async {
      logger.info('Leave game lobby');
      // Signal leaving the room by updating presence
      final event = Event.from(
        kind: 10312,
        tags: [
          ['a', '30312:${lobby.pubKey}:${lobby.id}', _relayUrl],
          ['hand', '0'],
        ],
        content: '',
        privkey: _privKey,
      );

      await _socket.send(event);
    },
    () => 'Unable to leave lobby',
  );

  @override
  Future<Iterable<String>> listPlayersInLobby(
    DateTime since,
  ) => guard(
    () async {
      logger.info('List players in Lobby since $since');
      // Create a subscription for ready players in the room
      final request = Request(
        'ready_players_${DateTime.now().millisecondsSinceEpoch}',
        [
          Filter(
            kinds: [10312],
            a: ['30312:${lobby.pubKey}:${lobby.id}'],
            since: since.serialize(),
            limit: 1,
          ),
        ],
      );

      final events = await _socket.getStoredEvents(request);
      return events
          .where(
            (event) => event.pubkey != _pubKey,
          )
          .where(
            (event) =>
                event.tags.any((tag) => tag[0] == 'hand' && tag[1] == '1'),
          )
          .fold<Set<String>>(
            <String>{},
            (acc, event) => {...acc, event.pubkey},
          );
    },
    () => 'Unable to list players in lobby',
  );

  @override
  Future<NostrRoom> startGame(String opponent) => guard(
    () async {
      // Create a unique identifier for the game
      final gameId = 'tic-tac-toe-game-${const Uuid().v4()}';

      logger
        ..info('Start game $gameId with player $opponent')
        ..info(
          '  - Watch the game ~> `\$nostr events --watch --json --kinds 1311 --filter a=30311:$_pubKey:$gameId`',
        );
      // Create a live activity event (kind: 30311)
      final event = Event.from(
        kind: 30311,
        tags: [
          ['d', gameId],
          ['title', 'Tic-Tac-Toe Game: $_pubKey vs $opponent'],
          ['summary', 'A game of tic-tac-toe'],
          ['status', 'live'],
          ['starts', '${DateTime.now().serialize()}'],
          ['current_participants', '2'],
          ['p', _pubKey, _relayUrl, 'Player1'],
          ['p', opponent, _relayUrl, 'Player2'],
        ],
        content: '',
        privkey: _privKey,
      );

      await _socket.send(event);

      return (id: gameId, pubKey: _pubKey);
    },
    () => 'Unable to create a new game',
  );

  @override
  Future<void> endGame(NostrRoom gameRoom) => guard(
    () async {
      // Update the live activity event to mark the game as ended
      final event = Event.from(
        kind: 30311,
        tags: [
          ['d', gameRoom.id],
          ['status', 'ended'],
          ['ends', '${DateTime.now().serialize()}'],
        ],
        content: '',
        privkey: _privKey,
      );

      await _socket.send(event);
    },
    () => 'Unable to end a game',
  );

  @override
  Stream<({NostrRoom room, String opponent})> listenForGameInvitations(
    DateTime since,
  ) => streamGuard(
    () async* {
      logger.info('Start listening for game invitations');
      // Create a subscription for game invitations
      final request = Request(
        'game_invitations',
        [
          Filter(
            kinds: [30311],
            p: [_pubKey],
            since: since.serialize(),
          ),
        ],
      );

      yield* _socket.listenEvents(request).map(
        (event) {
          final roomId = event.tags
              .where((tag) => tag[0] == 'd')
              .firstOrNull?[1];
          final roomPubKey = event.pubkey;
          if (roomId != null) {
            return (
              room: (id: roomId, pubKey: roomPubKey),
              opponent: event.pubkey,
            );
          }
        },
      ).whereNotNull;
    },
    () => 'Unable to listen for game invitations',
  );

  @override
  Future<void> makeMove(
    NostrRoom gameRoom,
    int cellIndex,
  ) => guard(
    () async {
      logger.info('Make move $gameRoom, $cellIndex');
      // Create a live chat message event (kind: 1311) to represent the move
      final event = Event.from(
        kind: 1311,
        tags: [
          ['a', '30311:${gameRoom.pubKey}:${gameRoom.id}', _relayUrl],
        ],
        content: '$cellIndex',
        privkey: _privKey,
      );

      await _socket.send(event);
    },
    () => 'Unable to make move',
  );

  @override
  Stream<int> listenForPlayerMoves(
    NostrRoom gameRoom,
    String player,
  ) => streamGuard(
    () async* {
      logger.info('Listen for moves $gameRoom');
      // Connect to the relay and subscribe to live chat messages (kind: 1311)
      // Create a subscription for the game moves
      final request = Request(
        'game_moves_${gameRoom.id}',
        [
          Filter(
            kinds: [1311],
            a: ['30311:${gameRoom.pubKey}:${gameRoom.id}'],
            authors: [player],
          ),
        ],
      );

      yield* _socket.listenEvents(request).map((event) {
        // Parse the cell index from the event content
        final cellIndex = int.tryParse(event.content);
        if (cellIndex == null) {
          logger.warning(
            '> Discards received move $event (unable to read cellIndex)',
          );
          return null;
        }
        logger.info('Received move $gameRoom, $cellIndex');
        return cellIndex;
      }).whereNotNull;
    },
    () => 'Unable to listen for player move',
  );
}
