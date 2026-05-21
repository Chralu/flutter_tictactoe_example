// To provide explicit tests with fully described states.
// ignore_for_file: avoid_redundant_argument_values

import 'package:bloc/bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

extension CubitX<T> on Cubit<T> {
  Future<void> waitUpdate() async {
    await stream.first;
  }
}

void main() {
  final defaultXPlayer = LocalPlayerStrategy();
  final defaultOPlayer = LocalPlayerStrategy();

  group('TicTacToeCubit', () {
    test('Initial state is empty board', () {
      expect(
        TicTacToeCubit(
          dimension: 2,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
        ).state,
        equals(
          TicTacToeState(
            xPlayer: defaultXPlayer,
            oPlayer: defaultOPlayer,
            currentPlayer: Player.x,
            status: GameStatus.pause,
            movesCount: 0,
            board: TicTacToeBoard(
              dimension: 2,
              value: const [
                null,
                null,
                null,
                null,
              ],
            ),
          ),
        ),
      );
    });

    blocTest(
      'Reset sets initial state',
      build: () => TicTacToeCubit(
        dimension: 2,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
      )..startGame(),
      act: (cubit) async {
        defaultXPlayer.onCellSelected(3);
        await cubit.waitUpdate();
        cubit.resetGame();
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              null,
              null,
              null,
              Player.x,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 0,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              null,
              null,
              null,
              null,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects column victory',
      build: () => TicTacToeCubit(
        dimension: 2,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
      )..startGame(),
      act: (cubit) async {
        defaultXPlayer.onCellSelected(0);
        await cubit.waitUpdate();

        defaultOPlayer.onCellSelected(1);
        await cubit.waitUpdate();

        defaultXPlayer.onCellSelected(2);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              null,
              null,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.o,
              null,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.o,
              Player.x,
              null,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects row victory',
      build: () => TicTacToeCubit(
        dimension: 2,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
      )..startGame(),
      act: (cubit) async {
        defaultXPlayer.onCellSelected(0);
        await cubit.waitUpdate();

        defaultOPlayer.onCellSelected(2);
        await cubit.waitUpdate();

        defaultXPlayer.onCellSelected(1);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              null,
              null,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              null,
              Player.o,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.x,
              Player.o,
              null,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects diagonal1 victory',
      build: () => TicTacToeCubit(
        dimension: 2,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
      )..startGame(),
      act: (cubit) async {
        defaultXPlayer.onCellSelected(0);
        await cubit.waitUpdate();

        defaultOPlayer.onCellSelected(2);
        await cubit.waitUpdate();

        defaultXPlayer.onCellSelected(3);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              null,
              null,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              null,
              Player.o,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              null,
              Player.o,
              Player.x,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects diagonal2 victory',
      build: () => TicTacToeCubit(
        dimension: 2,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
      )..startGame(),
      act: (cubit) async {
        defaultXPlayer.onCellSelected(1);
        await cubit.waitUpdate();

        defaultOPlayer.onCellSelected(0);
        await cubit.waitUpdate();

        defaultXPlayer.onCellSelected(2);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              null,
              Player.x,
              null,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.o,
              Player.x,
              null,
              null,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          xPlayer: defaultXPlayer,
          oPlayer: defaultOPlayer,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.o,
              Player.x,
              Player.x,
              null,
            ],
          ),
        ),
      ],
    );
  });

  blocTest<TicTacToeCubit, TicTacToeState>(
    'First player can play after game reset.',
    build: () => TicTacToeCubit(
      xPlayer: defaultXPlayer,
      oPlayer: defaultOPlayer,
      dimension: 2,
    )..startGame(),
    act: (cubit) async {
      defaultXPlayer.onCellSelected(0);
      await cubit.waitUpdate();

      defaultOPlayer.onCellSelected(1);
      await cubit.waitUpdate();

      cubit.resetGame();

      defaultXPlayer.onCellSelected(0);
      await cubit.waitUpdate();
    },
    expect: () => [
      TicTacToeState(
        currentPlayer: Player.o,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
        status: GameStatus.ongoing,
        movesCount: 1,
        board: TicTacToeBoard(
          dimension: 2,
          value: const [
            Player.x,
            null,
            null,
            null,
          ],
        ),
      ),
      TicTacToeState(
        currentPlayer: Player.x,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
        status: GameStatus.ongoing,
        movesCount: 2,
        board: TicTacToeBoard(
          dimension: 2,
          value: const [
            Player.x,
            Player.o,
            null,
            null,
          ],
        ),
      ),
      TicTacToeState(
        currentPlayer: Player.x,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
        status: GameStatus.ongoing,
        movesCount: 0,
        board: TicTacToeBoard(
          dimension: 2,
          value: const [
            null,
            null,
            null,
            null,
          ],
        ),
      ),
      TicTacToeState(
        currentPlayer: Player.o,
        xPlayer: defaultXPlayer,
        oPlayer: defaultOPlayer,
        status: GameStatus.ongoing,
        movesCount: 1,
        board: TicTacToeBoard(
          dimension: 2,
          value: const [
            Player.x,
            null,
            null,
            null,
          ],
        ),
      ),
    ],
  );
}
