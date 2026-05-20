import 'package:tictactoe/tictactoe/domain/player_strategy.dart';

enum TicTacToeGameMode {
  local(
    buildSecondPlayerStrategy: LocalPlayerStrategy.new,
  ),
  botEasy(
    buildSecondPlayerStrategy: RandomBotStrategy.new,
  ),
  botMedium(
    buildSecondPlayerStrategy: RandomBotStrategy.new,
  ),
  botHard(
    buildSecondPlayerStrategy: RandomBotStrategy.new,
  )
  ;

  const TicTacToeGameMode({required this.buildSecondPlayerStrategy});

  final PlayerStrategy Function() buildSecondPlayerStrategy;
}
