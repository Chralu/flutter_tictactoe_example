// Domain-specific error classes for the tic-tac-toe game

/// Base class for all game-related errors
abstract class GameError implements Exception {
  const GameError(this.message);
  final String message;

  @override
  String toString() => 'GameError: $message';
}

/// Error thrown when there are network connection issues
class NetworkConnectionError extends GameError {
  const NetworkConnectionError([String? message])
    : super(message ?? 'Network connection failed');
}

/// Error thrown when a game cannot be found
class GameNotFoundError extends GameError {
  const GameNotFoundError([String? message])
    : super(message ?? 'Game not found');
}

/// Error thrown during matchmaking process
class MatchmakingError extends GameError {
  const MatchmakingError([String? message])
    : super(message ?? 'Matchmaking failed');
}
