import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/theme/theme.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';
import 'package:tictactoe/tictactoe/widgets/reset_button.dart';
import 'package:tictactoe/tictactoe/widgets/tictactoe_board_view.dart';

class TicTacToePage extends StatelessWidget {
  const TicTacToePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicTacToeCubit(
        dimension: 3,
        xPlayer: LocalPlayerStrategy(),
        oPlayer: RandomBotStrategy(),
      )..startGame(),
      child: const TicTacToeView(),
    );
  }
}

class TicTacToeView extends StatelessWidget {
  const TicTacToeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: const [ThemeSelector()],
    ),
    body: const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GameStatusDisplay(),
          SizedBox(height: 30),
          TicTacToeBoardView(),
          SizedBox(height: 20),
          ResetButton(),
        ],
      ),
    ),
  );
}

class GameStatusDisplay extends StatelessWidget {
  const GameStatusDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final themeExtension = context.boardTheme;
    final gameStatus = context.select<TicTacToeCubit, GameStatus>(
      (cubit) => cubit.state.status,
    );
    final currentPlayer = context.select<TicTacToeCubit, Player>(
      (cubit) => cubit.state.currentPlayer,
    );
    final (statusText, textColor) = switch (gameStatus) {
      GameStatus.ongoing => (
        'Current player: ${currentPlayer == Player.x ? 'X' : 'O'}',
        Theme.of(context).textTheme.headlineSmall?.color ?? Colors.black,
      ),
      GameStatus.pause => (
        'Game paused',
        Theme.of(context).textTheme.headlineSmall?.color ?? Colors.black,
      ),

      GameStatus.xWins => (
        'Player X wins!',
        themeExtension.winStatusColor,
      ),
      GameStatus.oWins => (
        'Player O wins!',
        themeExtension.winStatusColor,
      ),
      GameStatus.draw => (
        'Game ended in a draw!',
        themeExtension.drawStatusColor,
      ),
    };

    return Text(
      statusText,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: textColor,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
