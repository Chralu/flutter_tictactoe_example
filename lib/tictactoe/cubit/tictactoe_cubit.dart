import 'package:bloc/bloc.dart';
import 'package:tictactoe/tictactoe/cubit/tictactoe_state.dart';

class TicTacToeCubit extends Cubit<TicTacToeState> {
  TicTacToeCubit({required int dimension})
    : super(TicTacToeState(board: TicTacToeBoard(dimension: dimension)));

  void makeMove(int index) {
    // Don't allow moves if game is over or cell is already occupied
    if (state.status != GameStatus.ongoing ||
        state.board.cells[index] != Player.none) {
      return;
    }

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

  void resetGame() {
    emit(TicTacToeState(board: state.board.copyWithReset()));
  }

  GameStatus _checkGameStatus(TicTacToeBoard board, int lastMoveCellIndex) {
    bool checkLine(Player player, Iterable<Player> line) =>
        line.every((tilePlayer) => tilePlayer == player);
    GameStatus playerWins(Player player) =>
        player == Player.x ? GameStatus.xWins : GameStatus.oWins;

    final currentPlayer = state.currentPlayer;

    // Check row
    final row = board.row(lastMoveCellIndex);
    if (checkLine(currentPlayer, row)) {
      return playerWins(currentPlayer);
    }

    // Check column
    final col = board.column(lastMoveCellIndex);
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
