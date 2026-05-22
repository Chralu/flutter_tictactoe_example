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

abstract class LocalPlayerStrategyI extends PlayerStrategy {}

/// Strategy for human players that listens to UI input.
class LocalPlayerStrategy implements LocalPlayerStrategyI {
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
    final emptyCellsIndexes = board.emptyCellIndexes();

    if (emptyCellsIndexes.isEmpty) {
      throw Exception('No empty cells available. Game should be over.');
    }

    // Return a random empty cell
    return emptyCellsIndexes
        .skip(Random().nextInt(emptyCellsIndexes.length))
        .first;
  }
}
