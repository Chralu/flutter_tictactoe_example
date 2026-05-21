import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/theme/theme.dart';
import 'package:tictactoe/tictactoe/cubit/tictactoe_cubit.dart';
import 'package:tictactoe/tictactoe/domain/domain.dart';

class TicTacToeBoardView extends StatelessWidget {
  const TicTacToeBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    final board = context.select<TicTacToeCubit, TicTacToeBoard>(
      (bloc) => bloc.state.board,
    );

    final currentPlayerStrategy = context
        .select<TicTacToeCubit, PlayerStrategy?>(
          (value) => value.state.currentPlayerStrategy,
        );
    final isLocalPlayer = currentPlayerStrategy is LocalPlayerStrategy;

    return Container(
      constraints: const BoxConstraints(
        maxWidth: 300,
        maxHeight: 300,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: board.dimension,
        ),
        itemCount: board.cellsCount,
        itemBuilder: (context, index) => TicTacToeBoardCellView(
          key: ValueKey(index),
          value: board.cells[index],
          onTap: isLocalPlayer
              ? () => currentPlayerStrategy.onCellSelected(index)
              : null,
        ),
      ),
    );
  }
}

class TicTacToeBoardCellView extends StatelessWidget {
  const TicTacToeBoardCellView({
    required this.value,
    required this.onTap,
    super.key,
  });

  final VoidCallback? onTap;
  final Player? value;

  @override
  Widget build(BuildContext context) {
    final themeExtension = context.boardTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _getCellColor(context, value),
          borderRadius: BorderRadius.circular(
            themeExtension.cellBorderRadius,
          ),
          boxShadow: const [BoxShadow(color: Colors.grey, blurRadius: 1)],
        ),
        child: Center(
          child: Text(
            _getCellSymbol(value),
            style: TextStyle(
              fontSize: themeExtension.symbolSize,
              fontWeight: FontWeight.bold,
              color: themeExtension.boardCellBackground,
            ),
          ),
        ),
      ),
    );
  }

  String _getCellSymbol(Player? player) => switch (player) {
    Player.x => 'X',
    Player.o => 'O',
    _ => '',
  };

  Color _getCellColor(BuildContext context, Player? player) {
    final theme = context.boardTheme;
    return switch (player) {
      Player.x => theme.xColor,
      Player.o => theme.oColor,
      _ => theme.boardCellBackground,
    };
  }
}
