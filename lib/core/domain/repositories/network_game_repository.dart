import 'dart:async';

/// Game repository that handles online game operations.
abstract class NetworkGameRepository<GameRoom, PlayerId> {
  Future<void> joinLobby();

  Future<void> leaveLobby();

  /// Lists players who are ready to play in the loubby.
  Future<Iterable<PlayerId>> listPlayersInLobby(
    DateTime since,
  );

  /// Starts a new game within a new room.
  /// [opponent] is the opponent identifier.
  /// Returns the created game room.
  Future<GameRoom> startGame(PlayerId opponent);

  /// Ends the game session.
  /// [gameRoom] is the unique identifier of the game.
  Future<void> endGame(GameRoom gameRoom);

  /// Listens for game invitations for current user.
  /// Returns a stream of game IDs for new game invitations.
  Stream<({GameRoom room, PlayerId opponent})> listenForGameInvitations(
    DateTime since,
  );

  /// Makes a move in the ongoing game.
  /// [gameRoom] is the unique identifier of the game.
  /// [cellIndex] is the index of the cell where the move is made.
  Future<void> makeMove(GameRoom gameRoom, int cellIndex);

  /// Listens for game moves in the specified game.
  /// [gameRoom] is the unique identifier of the game.
  /// Returns a stream of cell indices where moves are made.
  Stream<int> listenForPlayerMoves(GameRoom gameRoom, PlayerId player);
}
