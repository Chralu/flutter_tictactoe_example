// I like my TicTacToeCubit class name AND my tictactoe_cubit file name.
// ignore_for_file: prefer_file_naming_conventions
import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tictactoe/tictactoe/cubit/tictactoe_state.dart';
import 'package:tictactoe/tictactoe/domain/models/player.dart';
import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';
import 'package:tictactoe/tictactoe/domain/strategies/player_strategy.dart';

class TicTacToeCubit extends Cubit<TicTacToeState> {
  TicTacToeCubit({
    required PlayerStrategy xPlayer,
    required PlayerStrategy oPlayer,
    required int dimension,
  }) : super(
         TicTacToeState(
           board: TicTacToeBoard(dimension: dimension),
           xPlayer: xPlayer,
           oPlayer: oPlayer,
         ),
       );

  @override
  void onChange(Change<TicTacToeState> change) {
    super.onChange(change);

    final justStarts =
        change.nextState.status == GameStatus.ongoing &&
        change.nextState.board.emptyCellCount ==
            change.nextState.board.cellsCount;
    final switchesPlayer =
        change.nextState.status == GameStatus.ongoing &&
        change.currentState.currentPlayer != change.nextState.currentPlayer;
    if (justStarts || switchesPlayer) {
      final playerStrategy = change.nextState.currentPlayerStrategy;
      unawaited(
        _getPlayerMove(
          change.nextState.board,
          change.nextState.currentPlayer,
          playerStrategy,
        ),
      );
    }
  }

  Future<void> _getPlayerMove(
    TicTacToeBoard board,
    Player player,
    PlayerStrategy playerStrategy,
  ) async {
    int? move;
    do {
      move = await playerStrategy.getNextMove(
        board: board,
      );
    } while (!board.isMoveValid(player, move));

    _makeMove(move);
  }

  void _makeMove(int index) {
    // Create new board with the move
    final newBoard = state.board.copyWithMove(state.currentPlayer, index);

    // Check for win or draw
    final newStatus = _checkGameStatus(newBoard, index);
    final newMovesCount = state.movesCount + 1;

    // Switch player for next turn (unless game is over)
    final nextPlayer = newStatus == GameStatus.ongoing
        ? (state.currentPlayer == Player.x ? Player.o : Player.x)
        : state.currentPlayer;

    emit(
      state.copyWith(
        board: newBoard,
        currentPlayer: nextPlayer,
        status: newStatus,
        movesCount: newMovesCount,
      ),
    );
  }

  void startGame() {
    if (state.status != GameStatus.pause) return;

    emit(state.copyWith(status: GameStatus.ongoing));
  }

  void resetGame() {
    emit(
      TicTacToeState(
        xPlayer: state.xPlayer,
        oPlayer: state.oPlayer,
        board: state.board.emptyCopy(),
        status: GameStatus.ongoing,
      ),
    );
  }

  GameStatus _checkGameStatus(TicTacToeBoard board, int lastMoveCellIndex) {
    bool checkLine(Player player, Iterable<Player?> line) =>
        line.every((tilePlayer) => tilePlayer == player);
    GameStatus playerWins(Player player) =>
        player == Player.x ? GameStatus.xWins : GameStatus.oWins;

    final currentPlayer = state.currentPlayer;

    // Check row
    final row = board.row(board.rowIndex(lastMoveCellIndex));
    if (checkLine(currentPlayer, row)) {
      return playerWins(currentPlayer);
    }

    // Check column
    final col = board.column(board.columnIndex(lastMoveCellIndex));
    if (checkLine(currentPlayer, col)) {
      return playerWins(currentPlayer);
    }

    // Check diagonals
    if (board.isOnDiagonal1(lastMoveCellIndex) &&
        checkLine(currentPlayer, board.diagonal1())) {
      return playerWins(currentPlayer);
    }
    if (board.isOnDiagonal2(lastMoveCellIndex) &&
        checkLine(currentPlayer, board.diagonal2())) {
      return playerWins(currentPlayer);
    }

    // Check for draw
    if ((state.movesCount + 1) >= board.cellsCount) {
      return GameStatus.draw;
    }

    return GameStatus.ongoing;
  }
}
