import 'dart:async';
import 'dart:math';

import 'package:tictactoe/tictactoe/cubit/tictactoe_state.dart';
import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';

/// Interface defining how different player types make moves.
abstract class PlayerStrategy {
  /// Gets the next move for this player.
  ///
  /// Returns the cell index where the player wants to make a move.
  /// Throws an exception if no valid move can be made.
  Future<int> getNextMove({
    required TicTacToeBoard board,
  });

  /// The player type this strategy represents (X, O, or none).
  Player get playerType;
}

/// Strategy for human players that listens to UI input.
class LocalPlayerStrategy implements PlayerStrategy {
  final _moveController = StreamController<int>.broadcast();

  /// Call this method when the user taps a cell in the UI.
  void onCellSelected(int cellIndex) {
    _moveController.add(cellIndex);
  }

  @override
  Future<int> getNextMove({
    required TicTacToeBoard board,
  }) async => _moveController.stream.first;

  @override
  Player get playerType => Player.x;
}

/// Strategy for AI players that make random valid moves.
class RandomBotStrategy implements PlayerStrategy {
  @override
  Future<int> getNextMove({
    required TicTacToeBoard board,
  }) async {
    // Find all empty cells
    final emptyCells = <int>[];
    for (var cellIndex = 0; cellIndex < board.cellsCount; cellIndex++) {
      if (board.cells[cellIndex] == Player.none) {
        emptyCells.add(cellIndex);
      }
    }

    if (emptyCells.isEmpty) {
      throw Exception('No empty cells available. Game should be over.');
    }

    // Return a random empty cell
    return emptyCells[Random().nextInt(emptyCells.length)];
  }

  @override
  Player get playerType => Player.o;
}
