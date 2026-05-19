import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/theme/theme.dart';
import 'package:tictactoe/tictactoe/cubit/tictactoe_cubit.dart';
import 'package:tictactoe/tictactoe/cubit/tictactoe_state.dart';
import 'package:tictactoe/tictactoe/domain/domain.dart';

class TicTacToeBoardView extends StatelessWidget {
  const TicTacToeBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    final board = context.select<TicTacToeCubit, TicTacToeBoard>(
      (bloc) => bloc.state.board,
    );

    final themeExtension = Theme.of(
      context,
    ).extension<TicTacToeThemeExtension>()!;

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
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: isLocalPlayer
                ? () => currentPlayerStrategy.onCellSelected(index)
                : null,
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: themeExtension.boardCellBackground,
                border: Border.all(
                  color: themeExtension.boardCellBorder,
                  width: themeExtension.cellBorderWidth,
                ),
                borderRadius: BorderRadius.circular(
                  themeExtension.cellBorderRadius,
                ),
              ),
              child: Center(
                child: Text(
                  _getCellSymbol(board.cells[index]),
                  style: TextStyle(
                    fontSize: themeExtension.symbolSize,
                    fontWeight: FontWeight.bold,
                    color: _getCellColor(context, board.cells[index]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getCellSymbol(Player player) {
    switch (player) {
      case Player.x:
        return 'X';
      case Player.o:
        return 'O';
      case Player.none:
        return '';
    }
  }

  Color _getCellColor(BuildContext context, Player player) {
    final theme = context.boardTheme;
    switch (player) {
      case Player.x:
        return theme.xColor;
      case Player.o:
        return theme.oColor;
      case Player.none:
        return Colors.transparent;
    }
  }
}
