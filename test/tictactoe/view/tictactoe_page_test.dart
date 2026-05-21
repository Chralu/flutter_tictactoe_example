import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tictactoe/theme/cubit/theme_cubit.dart';
import 'package:tictactoe/theme/view/tictactoe_theme.dart';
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

    Future<void> pumpApp(WidgetTester tester, Widget child) => tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => cubit),
          BlocProvider(create: (_) => ThemeCubit()),
        ],
        child: Theme(
          data: TicTacToeThemeData.get(TicTacToeTheme.light),
          child: const TicTacToeView(),
        ),
      ),
    );

    testWidgets(
      'Shows current X player',
      (tester) async {
        when(() => cubit.state).thenReturn(
          TicTacToeState(
            board: TicTacToeBoard(dimension: 2),
            xPlayer: LocalPlayerStrategy(),
            oPlayer: LocalPlayerStrategy(),
            status: GameStatus.ongoing,
          ),
        );
        await pumpApp(
          tester,
          const TicTacToeView(),
        );

        await tester.pumpAndSettle();

        expect(find.text('Current player: X'), findsOneWidget);
      },
    );

    testWidgets(
      'Shows current O player',
      (tester) async {
        when(() => cubit.state).thenReturn(
          TicTacToeState(
            currentPlayer: Player.o,
            board: TicTacToeBoard(
              dimension: 2,
            ),
            xPlayer: LocalPlayerStrategy(),
            oPlayer: LocalPlayerStrategy(),
            status: GameStatus.ongoing,
          ),
        );
        await pumpApp(
          tester,
          const TicTacToeView(),
        );

        await tester.pumpAndSettle();

        expect(find.text('Current player: O'), findsOneWidget);
      },
    );
  });
}
