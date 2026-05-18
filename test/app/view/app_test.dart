// Ignore for testing purposes
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/app/app.dart';
import 'package:tictactoe/tictactoe/view/tictactoe_page.dart';

void main() {
  group('App', () {
    testWidgets('renders TicTacToe page', (tester) async {
      await tester.pumpWidget(App());
      expect(find.byType(TicTacToePage), findsOneWidget);
    });
  });
}
