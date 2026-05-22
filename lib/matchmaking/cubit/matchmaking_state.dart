part of 'matchmaking_cubit.dart';

sealed class MatchmakingState {
  const MatchmakingState();
}

final class MatchmakingInitial extends MatchmakingState {
  const MatchmakingInitial();
}

final class MatchmakingWaiting extends MatchmakingState {
  const MatchmakingWaiting();
}

final class MatchmakingSuccess<GameRoom, PlayerId> extends MatchmakingState
    with EquatableMixin {
  const MatchmakingSuccess(this.gameId, this.opponent, this.opponentTeam);
  final GameRoom gameId;
  final PlayerId opponent;
  final Player opponentTeam;

  @override
  List<Object?> get props => [gameId, opponent, opponentTeam];
}

final class MatchmakingFailure extends MatchmakingState with EquatableMixin {
  const MatchmakingFailure(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
