import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:tictactoe/tictactoe/domain/models/player.dart';

/// TicTacToe game board.
///
/// It is a square of [dimension] cells size.
@immutable
class TicTacToeBoard extends Equatable {
  TicTacToeBoard({required this.dimension, List<Player?>? value}) {
    cells = value ?? List<Player?>.generate(dimension * dimension, (_) => null);
  }

  /// Returns a copy of the board with [player] move
  /// on cell [cellIndex].
  TicTacToeBoard copyWithMove(Player player, int cellIndex) {
    final newValue = [...cells];
    newValue[cellIndex] = player;
    return TicTacToeBoard(dimension: dimension, value: newValue);
  }

  /// Returns a new empty board of same [dimension].
  TicTacToeBoard emptyCopy() => TicTacToeBoard(dimension: dimension);

  /// Returns an [Iterable] containing empty cells [cellIndex].
  Iterable<int> emptyCellIndexes() => [
    for (var cellIndex = 0; cellIndex < cellsCount; cellIndex++)
      if (cells[cellIndex] == null) cellIndex,
  ];

  int get emptyCellCount =>
      cells.fold(0, (acc, cell) => cell == null ? acc + 1 : acc);

  /// Returns the row index containing the cell [cellIndex].
  int rowIndex(int cellIndex) => cellIndex ~/ dimension;

  /// Returns an [Iterable] crawling the row [rowIndex].
  Iterable<Player?> row(int rowIndex) => [
    for (
      var cellIndex = rowIndex * dimension;
      cellIndex < (rowIndex + 1) * dimension;
      cellIndex++
    )
      cells[cellIndex],
  ];

  /// Returns the column index containing the cell [cellIndex].
  int columnIndex(int cellIndex) => cellIndex % dimension;

  /// Returns an [Iterable] crawling the column [columnIndex].
  Iterable<Player?> column(int columnIndex) => [
    for (var rowIndex = 0; rowIndex < dimension; rowIndex++)
      cells[columnIndex + rowIndex * dimension],
  ];

  /// Returns an [Iterable] crawling the top-left to bottom-right diagonal.
  Iterable<Player?> diagonal1() => [
    for (var i = 0; i < dimension; i++) cells[i + i * dimension],
  ];

  /// Returns an [Iterable] crawling the top-right to bottom-left diagonal.
  Iterable<Player?> diagonal2() => [
    for (var i = 0; i < dimension; i++)
      cells[dimension - i - 1 + i * dimension],
  ];

  /// Checks if [index] cell is on top-left to bottom-right diagonal.
  bool isOnDiagonal1(int index) => index % (dimension + 1) == 0;

  /// Checks if [index] cell is on top-right to bottom-left diagonal.
  bool isOnDiagonal2(int index) => index % (dimension - 1) == 0;

  /// The board's side length.
  final int dimension;

  /// The board's cells state.
  late final List<Player?> cells;

  /// The board's cells count.
  int get cellsCount => cells.length;

  @override
  List<Object?> get props => [cells];

  bool isMoveValid(Player player, int move) {
    // Don't allow moves if cell is already occupied
    return cells[move] == null;
  }
}
