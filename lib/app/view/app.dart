import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/l10n/l10n.dart';
import 'package:tictactoe/theme/theme.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (context) => ThemeCubit()),
    ],
    child: BlocBuilder<ThemeCubit, TicTacToeTheme>(
      builder: (context, theme) => MaterialApp(
        theme: TicTacToeThemeData.get(theme),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TicTacToePage(),
        routes: {
          '/tictactoe': (context) => const TicTacToePage(),
        },
      ),
    ),
  );
}
