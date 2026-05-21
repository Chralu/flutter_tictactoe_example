import 'package:tictactoe/tictactoe/domain/minimax_bot_strategy.dart';
import 'package:tictactoe/tictactoe/domain/models/player.dart';
import 'package:tictactoe/tictactoe/domain/player_strategy.dart';

enum TicTacToeGameMode {
  local,
  botEasy,
  botMedium,
  botHard,
  botExpert,
  ;

  PlayerStrategy Function() get buildSecondPlayerStrategy {
    switch (this) {
      case TicTacToeGameMode.local:
        return LocalPlayerStrategy.new;
      case TicTacToeGameMode.botEasy:
        return () => MinimaxBotStrategy.easy(Player.o);
      case TicTacToeGameMode.botMedium:
        return () => MinimaxBotStrategy.medium(Player.o);
      case TicTacToeGameMode.botHard:
        return () => MinimaxBotStrategy.hard(Player.o);
      case TicTacToeGameMode.botExpert:
        return () => MinimaxBotStrategy.expert(Player.o);
    }
  }
}
