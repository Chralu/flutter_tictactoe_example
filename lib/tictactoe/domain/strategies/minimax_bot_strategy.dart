import 'dart:developer';
import 'dart:math' as math;
import 'package:tictactoe/tictactoe/domain/models/player.dart';
import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';
import 'package:tictactoe/tictactoe/domain/strategies/player_strategy.dart';

/// AI strategy that uses the minimax algorithm with configurable difficulty.
class MinimaxBotStrategy implements PlayerStrategy {
  MinimaxBotStrategy({required this.botPlayer, required this.maxDepth}) {
    opponentPlayer = botPlayer == Player.x ? Player.o : Player.x;
  }

  factory MinimaxBotStrategy.easy(Player botPlayer) =>
      MinimaxBotStrategy(botPlayer: botPlayer, maxDepth: 1);
  factory MinimaxBotStrategy.medium(Player botPlayer) =>
      MinimaxBotStrategy(botPlayer: botPlayer, maxDepth: 3);
  factory MinimaxBotStrategy.hard(Player botPlayer) =>
      MinimaxBotStrategy(botPlayer: botPlayer, maxDepth: 5);
  factory MinimaxBotStrategy.expert(Player botPlayer) =>
      MinimaxBotStrategy(botPlayer: botPlayer, maxDepth: 9);

  /// The player this bot will play as (X or O)
  final Player botPlayer;

  /// The opponent player
  late final Player opponentPlayer;

  final int maxDepth;

  @override
  Future<int> getNextMove({required TicTacToeBoard board}) async =>
      _findBestMove(board);

  /// Finds the best move using minimax with depth limit
  int _findBestMove(TicTacToeBoard board) {
    const initialAlpha = -100000;
    const initialBeta = 100000;
    var bestScore = initialAlpha;
    final bestMoves = <int>[];

    for (var cellIndex = 0; cellIndex < board.cellsCount; cellIndex++) {
      if (board.cells[cellIndex] != null) continue;

      final newBoard = board.copyWithMove(botPlayer, cellIndex);
      final score = _minimax(newBoard, 0, false, initialAlpha, initialBeta);

      log('Cell $cellIndex => $score');
      if (score > bestScore) {
        bestScore = score;
        bestMoves
          ..clear()
          ..add(cellIndex);
      } else if (score == bestScore) {
        bestMoves.add(cellIndex);
      }
    }

    // If multiple moves have same score, pick randomly for variety
    return bestMoves[math.Random().nextInt(bestMoves.length)];
  }

  /// Recursive minimax with alpha-beta pruning and depth limit
  int _minimax(
    TicTacToeBoard board,
    int depth,
    bool isMaximizing,
    int alpha,
    int beta,
  ) {
    // Check depth limit first
    if (depth >= maxDepth) {
      return _evaluateBoard(board);
    }

    // Check if game is over
    final result = _checkGameResult(board);
    if (result != null) {
      return result;
    }

    // Maximizing player (bot)
    if (isMaximizing) {
      var bestScore = alpha;

      for (var cellIndex = 0; cellIndex < board.cellsCount; cellIndex++) {
        if (board.cells[cellIndex] != null) continue;

        final newBoard = board.copyWithMove(botPlayer, cellIndex);
        final score = _minimax(newBoard, depth + 1, false, bestScore, beta);

        bestScore = math.max(bestScore, score);

        // Alpha-beta pruning
        if (beta <= bestScore) break;
      }

      return bestScore;
    }
    // Minimizing player (opponent)
    else {
      var bestScore = beta;

      for (var cellIndex = 0; cellIndex < board.cellsCount; cellIndex++) {
        if (board.cells[cellIndex] != null) continue;

        final newBoard = board.copyWithMove(opponentPlayer, cellIndex);
        final score = _minimax(newBoard, depth + 1, true, alpha, bestScore);

        bestScore = math.min(bestScore, score);

        // Alpha-beta pruning
        if (bestScore <= alpha) break;
      }

      return bestScore;
    }
  }

  Iterable<Iterable<Player?>> _winningLines(TicTacToeBoard board) => [
    ...List.generate(board.dimension, (i) => board.row(i)),
    ...List.generate(board.dimension, (i) => board.column(i)),
    board.diagonal1(),
    board.diagonal2(),
  ];

  /// Evaluate board position (used when depth limit reached)
  ///
  /// Score is between [-board.size ^ 2, board.size ^ 2]
  int _evaluateBoard(TicTacToeBoard board) => _winningLines(
    board,
  ).fold(0, (sum, line) => sum + _evaluateLine(line));

  /// Evaluate a line (row, column, or diagonal)
  int _evaluateLine(Iterable<Player?> line) {
    var botCount = 0;
    var opponentCount = 0;
    var emptyCount = 0;

    for (final cell in line) {
      if (cell == botPlayer) {
        botCount++;
      } else if (cell == opponentPlayer) {
        opponentCount++;
      } else {
        emptyCount++;
      }
    }

    // Bot can win - high priority
    if (botCount == line.length - 1 && emptyCount == 1) return 1000;
    // Opponent can win - must block - high priority
    if (opponentCount == line.length - 1 && emptyCount == 1) {
      return -1000;
    }
    // Bot has one, opponent has none - low priority
    if (botCount > 0 && opponentCount == 0) return 1;
    // Opponent has one, bot has none - low priority
    if (opponentCount > 0 && botCount == 0) return -1;

    return 0;
  }

  /// Check game result and return score
  int? _checkGameResult(TicTacToeBoard board) {
    for (final line in _winningLines(board)) {
      if (_isWinningLine(line, botPlayer)) {
        return 10000; // Win - highest priority
      }
      if (_isWinningLine(line, opponentPlayer)) {
        return -10000; // Loss - lowest priority
      }
    }

    if (_isBoardFull(board)) return 0;
    return null;
  }

  bool _isWinningLine(Iterable<Player?> line, Player player) {
    return line.every((cell) => cell == player);
  }

  bool _isBoardFull(TicTacToeBoard board) {
    return board.cells.every((cell) => cell != null);
  }
}
