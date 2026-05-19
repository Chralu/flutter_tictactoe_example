import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/tictactoe/cubit/tictactoe_state.dart';
import 'package:tictactoe/tictactoe/domain/domain.dart';

void main() {
  group('PlayerStrategy', () {
    group('LocalPlayerStrategy', () {
      test('should return cell index when user selects cell', () async {
        final strategy = LocalPlayerStrategy();
        final board = TicTacToeBoard(dimension: 3);

        final moveFuture = strategy.getNextMove(board: board);

        await Future<void>.delayed(const Duration(milliseconds: 10));

        strategy.onCellSelected(0);

        final move = await moveFuture.timeout(const Duration(seconds: 5));

        expect(move, 0);
      });
    });

    group('RandomBotStrategy', () {
      test('should return valid empty cell index', () async {
        final strategy = RandomBotStrategy();
        final board = TicTacToeBoard(dimension: 3);

        final move = await strategy.getNextMove(board: board);

        expect(move, isA<int>());
        expect(move, greaterThanOrEqualTo(0));
        expect(move, lessThan(9));
        expect(board.cells[move], Player.none);
      });

      test('should throw exception when no empty cells', () async {
        final strategy = RandomBotStrategy();
        final board = TicTacToeBoard(
          dimension: 3,
          value: List.filled(9, Player.x),
        );

        expect(
          strategy.getNextMove(board: board),
          throwsException,
        );
      });
    });
  });
}
