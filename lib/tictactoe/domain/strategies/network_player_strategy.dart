import 'dart:async';

import 'package:tictactoe/core/domain/repositories/network_game_repository.dart';
import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';
import 'package:tictactoe/tictactoe/domain/strategies/player_strategy.dart';

/// Strategy for network players that interact with a Nostr game repository.

class NetworkLocalPlayerStrategy<GameRoom, PlayerId>
    extends LocalPlayerStrategy {
  NetworkLocalPlayerStrategy({
    required NetworkGameRepository<GameRoom, PlayerId> gameRepository,
    required GameRoom gameId,
  }) : _gameRepository = gameRepository,
       _gameId = gameId;
  final NetworkGameRepository<GameRoom, PlayerId> _gameRepository;
  final GameRoom _gameId;

  @override
  Future<void> onCellSelected(int cellIndex) async {
    await _gameRepository.makeMove(_gameId, cellIndex);
    super.onCellSelected(cellIndex);
  }
}

class NetworkRemotePlayerStrategy<GameRoom, PlayerId>
    implements PlayerStrategy {
  NetworkRemotePlayerStrategy({
    required NetworkGameRepository<GameRoom, PlayerId> gameRepository,
    required GameRoom gameId,
    required PlayerId player,
  }) : _gameRepository = gameRepository,
       _gameId = gameId,
       _playerId = player;
  final NetworkGameRepository<GameRoom, PlayerId> _gameRepository;
  final GameRoom _gameId;
  final PlayerId _playerId;

  @override
  Future<int> getNextMove({required TicTacToeBoard board}) async {
    final moveStream = _gameRepository.listenForPlayerMoves(_gameId, _playerId);
    return moveStream.first;
  }
}
