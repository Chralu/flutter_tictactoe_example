// import 'package:bloc/bloc.dart';

import 'package:flutter/material.dart';
import 'package:tictactoe/core/core.dart';
import 'package:tictactoe/l10n/gen/app_localizations.dart';
import 'package:tictactoe/matchmaking/matchmaking.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

void _goLocalPlayers(BuildContext context) => Navigator.of(context).push(
  TicTacToeRouteBuilders.circleClip<void>(
    builder: (context) => TicTacToePage(
      xPlayerStrategy: LocalPlayerStrategy(),
      oPlayerStrategy: LocalPlayerStrategy(),
    ),
  ),
);

void _goNetworkPlayers(
  BuildContext context,
) => Navigator.of(context).push(
  TicTacToeRouteBuilders.circleClip<void>(
    builder: (context) => const MatchmakingPage(),
  ),
);

void _goBotEasy(BuildContext context) => Navigator.of(context).push(
  TicTacToeRouteBuilders.circleClip<void>(
    builder: (context) => TicTacToePage(
      xPlayerStrategy: LocalPlayerStrategy(),
      oPlayerStrategy: MinimaxBotStrategy.easy(Player.o),
    ),
  ),
);

void _goBotMedium(BuildContext context) => Navigator.of(context).push(
  TicTacToeRouteBuilders.circleClip<void>(
    builder: (context) => TicTacToePage(
      xPlayerStrategy: LocalPlayerStrategy(),
      oPlayerStrategy: MinimaxBotStrategy.medium(Player.o),
    ),
  ),
);

void _goBotHard(BuildContext context) => Navigator.of(context).push(
  TicTacToeRouteBuilders.circleClip<void>(
    builder: (context) => TicTacToePage(
      xPlayerStrategy: LocalPlayerStrategy(),
      oPlayerStrategy: MinimaxBotStrategy.hard(Player.o),
    ),
  ),
);

void _goBotExpert(BuildContext context) => Navigator.of(context).push(
  TicTacToeRouteBuilders.circleClip<void>(
    builder: (context) => TicTacToePage(
      xPlayerStrategy: LocalPlayerStrategy(),
      oPlayerStrategy: MinimaxBotStrategy.expert(Player.o),
    ),
  ),
);

enum GameModeInfo {
  local(
    Colors.lightBlue,
    _goLocalPlayers,
  ),
  network(
    Colors.indigoAccent,
    _goNetworkPlayers,
  ),
  botEasy(
    Colors.lime,
    _goBotEasy,
  ),
  botMedium(
    Colors.orangeAccent,
    _goBotMedium,
  ),
  botHard(
    Colors.redAccent,
    _goBotHard,
  ),
  botExpert(
    Colors.purpleAccent,
    _goBotExpert,
  ),
  ;

  const GameModeInfo(this.color, this.onTap);
  final Color color;
  final void Function(BuildContext context) onTap;

  String title(AppLocalizations localizations) => switch (this) {
    local => localizations.gameModeLocal,
    network => localizations.gameModeNetwork,
    botEasy => localizations.gameModeBotEasy,
    botMedium => localizations.gameModeBotMedium,
    botHard => localizations.gameModeBotHard,
    botExpert => localizations.gameModeBotExpert,
  };
}

class GameModesCarousel extends StatefulWidget {
  const GameModesCarousel({required this.onSelect, super.key});

  final void Function(GameModeInfo gameModeInfo) onSelect;

  @override
  State<GameModesCarousel> createState() => _GameModesCarouselState();
}

class _GameModesCarouselState extends State<GameModesCarousel> {
  final CarouselController controller = CarouselController(initialItem: 1);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height / 2),
      child: CarouselView.weighted(
        controller: controller,
        itemSnapping: true,
        flexWeights: const <int>[1, 7, 1],
        // onTap: (value) => ,
        enableSplash: false,
        children: GameModeInfo.values.map((gameModeInfo) {
          return GameModeCard(
            gameModeInfo: gameModeInfo,
            onTap: () => gameModeInfo.onTap(context),
          ).bounceOnTouch();
        }).toList(),
      ),
    );
  }
}

class GameModeCard extends StatelessWidget {
  const GameModeCard({
    required this.gameModeInfo,
    required this.onTap,
    super.key,
  });

  final GameModeInfo gameModeInfo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: gameModeInfo.color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Stack(
        children: <Widget>[
          Align(
            alignment: .bottomStart,
            child: Padding(
              padding: const .all(18),
              child: Text(
                gameModeInfo.title(AppLocalizations.of(context)),
                overflow: .clip,
                softWrap: false,
                style:
                    Theme.of(
                      context,
                    ).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
