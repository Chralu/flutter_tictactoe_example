import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/tictactoe/domain/models/player.dart';
import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';
import 'package:tictactoe/tictactoe/domain/strategies/minimax_bot_strategy.dart';

void main() {
  group('MinimaxBotStrategy', () {
    test('should make valid blocking move', () async {
      final bot = MinimaxBotStrategy(botPlayer: Player.o, maxDepth: 3);
      final board = TicTacToeBoard(
        dimension: 3,
        value: const [
          Player.x, Player.x, null, // X can win by taking (2)
          null, null, null,
          null, null, null,
        ],
      );

      final move = await bot.getNextMove(board: board);
      // Should block opponent
      expect(move, isA<int>());
      expect(move, equals(2));
    });

    test(
      'should block opponent winning move on 3x3 board for 8th turn',
      () async {
        final board = TicTacToeBoard(
          dimension: 3,
          value: const [
            Player.x, null, Player.o,
            Player.o, Player.o, Player.x,
            Player.x, null, Player.x, // X can win by taking (7)
          ],
        );

        final bot = MinimaxBotStrategy(botPlayer: Player.o, maxDepth: 9);
        final move = await bot.getNextMove(board: board);

        expect(
          move,
          equals(7),
          reason: 'Bot should block opponent win in row 3',
        );
      },
    );
  });
}
