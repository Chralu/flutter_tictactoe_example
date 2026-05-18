import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

enum Player { x, o, none }

enum GameStatus { ongoing, xWins, oWins, draw }

/// TicTacToe game board.
///
/// It is a square of [dimension] cells size.
@immutable
class TicTacToeBoard extends Equatable {
  TicTacToeBoard({required this.dimension, List<Player>? value}) {
    cells =
        value ??
        List<Player>.generate(dimension * dimension, (_) => Player.none);
  }

  /// Returns a copy of the board with [player] move
  /// on cell [cellIndex].
  TicTacToeBoard copyWithMove(Player player, int cellIndex) {
    final newValue = [...cells];
    newValue[cellIndex] = player;
    return TicTacToeBoard(dimension: dimension, value: newValue);
  }

  /// Returns a new empty board of same [dimension].
  TicTacToeBoard copyWithReset() => TicTacToeBoard(dimension: dimension);

  /// Returns an [Iterable] crawling the line containing [cellIndex] cell.
  Iterable<Player> row(int cellIndex) {
    final rowIndex = cellIndex ~/ dimension;
    return cells.getRange(
      rowIndex * dimension,
      (rowIndex + 1) * dimension,
    );
  }

  /// Returns an [Iterable] crawling the column containing [cellIndex] cell.
  Iterable<Player> column(int cellIndex) {
    final columnIndex = cellIndex % dimension;
    return [
      for (var rowIndex = 0; rowIndex < dimension; rowIndex++)
        cells[columnIndex + rowIndex * dimension],
    ];
  }

  /// Returns an [Iterable] crawling the top-left to bottom-right diagonal.
  Iterable<Player> diagonal1() => [
    for (var i = 0; i < dimension; i++) cells[i + i * dimension],
  ];

  /// Returns an [Iterable] crawling the top-right to bottom-left diagonal.
  Iterable<Player> diagonal2() => [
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
  late final List<Player> cells;

  /// The board's cells count.
  int get cellsCount => cells.length;

  @override
  List<Object?> get props => [cells];
}

class TicTacToeState extends Equatable {
  const TicTacToeState({
    required this.board,
    this.currentPlayer = Player.x,
    this.status = GameStatus.ongoing,
    this.movesCount = 0,
  });

  final TicTacToeBoard board;
  final Player currentPlayer;
  final GameStatus status;
  final int movesCount;

  TicTacToeState copyWith({
    TicTacToeBoard? board,
    Player? currentPlayer,
    GameStatus? status,
    int? movesCount,
  }) {
    return TicTacToeState(
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      status: status ?? this.status,
      movesCount: movesCount ?? this.movesCount,
    );
  }

  @override
  List<Object?> get props => [board, currentPlayer, status, movesCount];
}
