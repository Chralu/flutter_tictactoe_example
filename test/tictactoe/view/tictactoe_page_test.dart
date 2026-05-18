import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

import '../../helpers/helpers.dart';

class MockTicTacToeCubit extends MockCubit<TicTacToeState>
    implements TicTacToeCubit {}

void main() {
  group('TicTacToePage', () {
    late TicTacToeCubit cubit;
    setUp(
      () {
        cubit = MockTicTacToeCubit();
      },
    );

    testWidgets(
      'Shows current player',
      (tester) async {
        when(() => cubit.state).thenReturn(
          TicTacToeState(
            board: TicTacToeBoard(
              dimension: 2,
            ),
          ),
        );
        await tester.pumpApp(
          BlocProvider(create: (_) => cubit, child: const TicTacToeView()),
        );

        expect(find.text('Current player: X'), findsOneWidget);
      },
    );

    testWidgets(
      'Shows current player',
      (tester) async {
        when(() => cubit.state).thenReturn(
          TicTacToeState(
            currentPlayer: Player.o,
            board: TicTacToeBoard(
              dimension: 2,
            ),
          ),
        );
        await tester.pumpApp(
          BlocProvider(create: (_) => cubit, child: const TicTacToeView()),
        );

        expect(find.text('Current player: O'), findsOneWidget);
      },
    );
  });
}
