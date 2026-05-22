// import 'package:bloc/bloc.dart';

import 'package:flutter/material.dart';
import 'package:tictactoe/core/router.dart';
import 'package:tictactoe/core/widgets/bounce_on_touch.dart';
import 'package:tictactoe/matchmaking/view/matchmaking_page.dart';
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
    'Local players',
    Colors.lightBlue,
    _goLocalPlayers,
  ),
  network(
    'Network players',
    Colors.indigoAccent,
    _goNetworkPlayers,
  ),
  botEasy(
    'Bot easy',
    Colors.lime,
    _goBotEasy,
  ),
  botMedium(
    'Bot medium',
    Colors.orangeAccent,
    _goBotMedium,
  ),
  botHard(
    'Bot hard',
    Colors.redAccent,
    _goBotHard,
  ),
  botExpert(
    'Bot expert',
    Colors.purpleAccent,
    _goBotExpert,
  ),
  ;

  const GameModeInfo(this.title, this.color, this.onTap);
  final String title;
  final Color color;
  final void Function(BuildContext context) onTap;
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
                gameModeInfo.title,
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
