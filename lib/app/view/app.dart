import 'package:flutter/material.dart';
import 'package:tictactoe/l10n/l10n.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        useMaterial3: true,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const TicTacToePage(),
      routes: {
        '/tictactoe': (context) => const TicTacToePage(),
      },
    );
  }
}
