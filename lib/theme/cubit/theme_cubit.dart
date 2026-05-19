import 'package:flutter_bloc/flutter_bloc.dart';

enum TicTacToeTheme {
  light,
  dark,
}

class ThemeCubit extends Cubit<TicTacToeTheme> {
  ThemeCubit() : super(TicTacToeTheme.light);

  void setLightTheme() {
    emit(TicTacToeTheme.light);
  }

  void setDarkTheme() {
    emit(TicTacToeTheme.dark);
  }
}
