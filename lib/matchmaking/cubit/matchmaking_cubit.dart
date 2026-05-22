import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tictactoe/core/domain/repositories/network_game_repository.dart';
import 'package:tictactoe/tictactoe/domain/models/player.dart';

part 'matchmaking_state.dart';

/// Cubit for handling matchmaking logic
class MatchmakingCubit<GameRoom, PlayerId> extends Cubit<MatchmakingState> {
  MatchmakingCubit(
    this._gameRepository,
  ) : super(const MatchmakingInitial());

  final NetworkGameRepository<GameRoom, PlayerId> _gameRepository;

  /// Start the matchmaking process
  static const _matchmakingTimeout = Duration(seconds: 10);

  Future<void> findOpponent() async {
    try {
      await _findOpponent().timeout(
        _matchmakingTimeout,
      );
    } on Exception catch (e) {
      emit(
        MatchmakingFailure(e.toString()),
      ); // TODO(Chralu): create a MatchmakingFailure sealed class. Values should be 'TechnicalError', 'Timeout'
    }
  }

  Future<void> _findOpponent() async {
    emit(const MatchmakingWaiting());

    // Look for any people waiting for game
    final readyPlayers = await _gameRepository.listPlayersInLobby(
      DateTime.now().subtract(_matchmakingTimeout),
    );

    if (readyPlayers.isNotEmpty) {
      // Send invitation
      final gameId = await _gameRepository.startGame(readyPlayers.first);
      emit(MatchmakingSuccess(gameId, readyPlayers.first, Player.o));
      return;
    }

    // If no match, join the global matchmaking room
    final loungeJoinDate = DateTime.now();
    await _gameRepository.joinLobby();

    // Listen for game invitations from opponents
    final invitation = await _gameRepository
        .listenForGameInvitations(loungeJoinDate)
        .first;
    await _gameRepository.leaveLobby();
    emit(
      MatchmakingSuccess(
        invitation.room,
        invitation.opponent,
        Player.x,
      ),
    );
  }

  /// Cancel matchmaking and clean up
  Future<void> cancelMatchmaking() async {
    try {
      await _gameRepository.leaveLobby();
      emit(const MatchmakingInitial());
    } on Exception {
      // Ignore errors during cleanup
    }
  }
}
