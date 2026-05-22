import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/core/widgets/animations.dart';
import 'package:tictactoe/l10n/l10n.dart';
import 'package:tictactoe/theme/theme.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';
import 'package:tictactoe/tictactoe/widgets/reset_button.dart';
import 'package:tictactoe/tictactoe/widgets/tictactoe_board_view.dart';

class TicTacToePage extends StatelessWidget {
  const TicTacToePage({
    required this.xPlayerStrategy,
    required this.oPlayerStrategy,
    super.key,
  });

  final PlayerStrategy xPlayerStrategy;
  final PlayerStrategy oPlayerStrategy;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicTacToeCubit(
        dimension: 3,
        xPlayer: xPlayerStrategy,
        oPlayer: oPlayerStrategy,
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
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const GameStatusDisplay().appear(),
          const SizedBox(height: 30),
          const TicTacToeBoardView().appear(
            delay: const Duration(milliseconds: 300),
          ),
          const SizedBox(height: 20),
          const ResetButton().appear(delay: const Duration(milliseconds: 400)),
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
    final playerSymbol = currentPlayer == Player.x ? 'X' : 'O';
    final (statusText, textColor) = switch (gameStatus) {
      GameStatus.ongoing => (
        AppLocalizations.of(context).currentPlayerTurn(playerSymbol),
        Theme.of(context).textTheme.headlineSmall?.color ?? Colors.black,
      ),
      GameStatus.pause => (
        AppLocalizations.of(context).gamePaused,
        Theme.of(context).textTheme.headlineSmall?.color ?? Colors.black,
      ),

      GameStatus.xWins => (
        AppLocalizations.of(context).playerXWins,
        themeExtension.winStatusColor,
      ),
      GameStatus.oWins => (
        AppLocalizations.of(context).playerOWins,
        themeExtension.winStatusColor,
      ),
      GameStatus.draw => (
        AppLocalizations.of(context).gameEndedDraw,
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
