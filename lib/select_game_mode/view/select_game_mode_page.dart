import 'package:flutter/material.dart';
import 'package:tictactoe/select_game_mode/view/select_game_mode_carousel.dart';

class SelectGameModePage extends StatelessWidget {
  const SelectGameModePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SelectGameModeView();
  }
}

class SelectGameModeView extends StatelessWidget {
  const SelectGameModeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const SelectGameModeTitle(),
          Expanded(
            child: Center(
              child: GameModesCarousel(
                onSelect: (_) {},
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class SelectGameModeTitle extends StatelessWidget {
  const SelectGameModeTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48, bottom: 24),
      child: Center(
        child: Text(
          'TicTacToe',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
