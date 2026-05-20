// Ignore for testing purposes
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/app/app.dart';
import 'package:tictactoe/select_game_mode/select_game_mode.dart';

void main() {
  group('App', () {
    testWidgets('renders Game Selection page', (tester) async {
      await tester.pumpWidget(App());
      expect(find.byType(SelectGameModePage), findsOneWidget);
    });
  });
}
