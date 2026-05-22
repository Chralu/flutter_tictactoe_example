import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tictactoe/core/core.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

part 'matchmaking_state.dart';

/// Cubit for handling matchmaking logic
class MatchmakingCubit<GameRoom, PlayerId> extends Cubit<MatchmakingState> {
  MatchmakingCubit(this._gameRepository, {Duration? matchmakingTimeout})
    : _matchmakingTimeout = matchmakingTimeout ?? const Duration(seconds: 10),
      super(const MatchmakingInitial());

  final NetworkGameRepository<GameRoom, PlayerId> _gameRepository;

  /// Start the matchmaking process
  late final Duration _matchmakingTimeout;

  Future<void> findOpponent() async {
    try {
      await _findOpponent().timeout(
        _matchmakingTimeout,
      );
    } on TimeoutException catch (e, stack) {
      emit(
        MatchmakingFailure(TimeoutFailure('', e, stack)),
      );
    } on Failure catch (e) {
      emit(
        MatchmakingFailure(e),
      );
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
    } on Failure {
      // Ignore errors during cleanup
    }
  }
}
