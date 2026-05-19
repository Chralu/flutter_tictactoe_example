import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/theme/cubit/theme_cubit.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final currentTheme = context.watch<ThemeCubit>().state;

    return switch (currentTheme) {
      TicTacToeTheme.light => _ThemeButton(
        label: 'Dark',
        icon: Icons.dark_mode,
        onPressed: () => context.read<ThemeCubit>().setDarkTheme(),
      ),
      TicTacToeTheme.dark => _ThemeButton(
        label: 'Light',
        icon: Icons.light_mode,
        onPressed: () => context.read<ThemeCubit>().setLightTheme(),
      ),
    };
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon),
    onPressed: onPressed,
    // color: isSelected ? Theme.of(context).colorScheme.primary : null,
    tooltip: '$label Theme',
  );
}
