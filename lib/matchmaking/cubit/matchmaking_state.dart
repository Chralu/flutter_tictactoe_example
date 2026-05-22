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

final class MatchmakingSuccess<GameRoom, PlayerId> extends MatchmakingState {
  const MatchmakingSuccess(this.gameId, this.opponent, this.opponentTeam);
  final GameRoom gameId;
  final PlayerId opponent;
  final Player opponentTeam;
}

final class MatchmakingFailure extends MatchmakingState {
  const MatchmakingFailure(this.error);
  final String error;
}
