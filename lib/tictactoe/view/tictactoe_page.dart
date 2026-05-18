import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';
import 'package:tictactoe/tictactoe/widgets/reset_button.dart';
import 'package:tictactoe/tictactoe/widgets/tictactoe_board_view.dart';

class TicTacToePage extends StatelessWidget {
  const TicTacToePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicTacToeCubit(dimension: 3),
      child: const TicTacToeView(),
    );
  }
}

class TicTacToeView extends StatelessWidget {
  const TicTacToeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tic-Tac-Toe')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GameStatusDisplay(),
            SizedBox(height: 30),
            TicTacToeBoardView(),
            SizedBox(height: 30),
            ResetButton(),
          ],
        ),
      ),
    );
  }
}

class GameStatusDisplay extends StatelessWidget {
  const GameStatusDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicTacToeCubit, TicTacToeState>(
      builder: (context, state) {
        final (statusText, textColor) = switch (state.status) {
          GameStatus.ongoing => (
            'Current player: ${state.currentPlayer == Player.x ? 'X' : 'O'}',
            Theme.of(context).textTheme.headlineSmall?.color ?? Colors.black,
          ),

          GameStatus.xWins => (
            'Player X wins!',
            Colors.green,
          ),
          GameStatus.oWins => ('Player O wins!', Colors.green),
          GameStatus.draw => ('Game ended in a draw!', Colors.orange),
        };

        return Text(
          statusText,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }
}
