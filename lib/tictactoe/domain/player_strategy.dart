import 'dart:async';
import 'dart:math';

import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';

/// Interface defining how different player types make moves.
abstract class PlayerStrategy {
  /// Gets the next move for this player.
  ///
  /// Returns the cell index where the player wants to make a move.
  Future<int> getNextMove({
    required TicTacToeBoard board,
  });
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
      if (board.cells[cellIndex] == null) {
        emptyCells.add(cellIndex);
      }
    }

    if (emptyCells.isEmpty) {
      throw Exception('No empty cells available. Game should be over.');
    }

    // Return a random empty cell
    return emptyCells[Random().nextInt(emptyCells.length)];
  }
}
