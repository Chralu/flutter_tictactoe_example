// To provide explicit tests with fully described states.
// ignore_for_file: avoid_redundant_argument_values

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

void main() {
  group('TicTacToeCubit', () {
    test('Initial state is empty board', () {
      expect(
        TicTacToeCubit(dimension: 2).state,
        equals(
          TicTacToeState(
            currentPlayer: Player.x,
            status: GameStatus.ongoing,
            movesCount: 0,
            board: TicTacToeBoard(
              dimension: 2,
              value: const [
                Player.none,
                Player.none,
                Player.none,
                Player.none,
              ],
            ),
          ),
        ),
      );
    });

    blocTest(
      'Reset sets initial state',
      build: () => TicTacToeCubit(dimension: 2),
      act: (cubit) {
        cubit
          ..makeMove(3)
          ..resetGame();
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.none,
              Player.none,
              Player.none,
              Player.x,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.ongoing,
          movesCount: 0,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.none,
              Player.none,
              Player.none,
              Player.none,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects column victory',
      build: () => TicTacToeCubit(dimension: 2),
      act: (cubit) {
        cubit
          ..makeMove(0)
          ..makeMove(1)
          ..makeMove(2);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.none,
              Player.none,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.o,
              Player.none,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.o,
              Player.x,
              Player.none,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects row victory',
      build: () => TicTacToeCubit(dimension: 2),
      act: (cubit) {
        cubit
          ..makeMove(0)
          ..makeMove(2)
          ..makeMove(1);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.none,
              Player.none,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.none,
              Player.o,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.x,
              Player.o,
              Player.none,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects diagonal1 victory',
      build: () => TicTacToeCubit(dimension: 2),
      act: (cubit) {
        cubit
          ..makeMove(0)
          ..makeMove(2)
          ..makeMove(3);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.none,
              Player.none,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.none,
              Player.o,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.x,
              Player.none,
              Player.o,
              Player.x,
            ],
          ),
        ),
      ],
    );

    blocTest(
      'Detects diagonal2 victory',
      build: () => TicTacToeCubit(dimension: 2),
      act: (cubit) {
        cubit
          ..makeMove(1)
          ..makeMove(0)
          ..makeMove(2);
      },
      expect: () => [
        TicTacToeState(
          currentPlayer: Player.o,
          status: GameStatus.ongoing,
          movesCount: 1,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.none,
              Player.x,
              Player.none,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.ongoing,
          movesCount: 2,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.o,
              Player.x,
              Player.none,
              Player.none,
            ],
          ),
        ),
        TicTacToeState(
          currentPlayer: Player.x,
          status: GameStatus.xWins,
          movesCount: 3,
          board: TicTacToeBoard(
            dimension: 2,
            value: const [
              Player.o,
              Player.x,
              Player.x,
              Player.none,
            ],
          ),
        ),
      ],
    );
  });
}
