import 'package:flutter/material.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

void _goLocalPlayers(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => const TicTacToePage(
      gameMode: TicTacToeGameMode.local,
    ),
  ),
);

void _goBotEasy(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => const TicTacToePage(
      gameMode: TicTacToeGameMode.botEasy,
    ),
  ),
);

void _goBotMedium(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => const TicTacToePage(
      gameMode: TicTacToeGameMode.botMedium,
    ),
  ),
);

enum GameModeInfo {
  image0(
    'Local players',
    Colors.lightBlue,
    _goLocalPlayers,
  ),
  image1(
    'Bot easy',
    Colors.lime,
    _goBotEasy,
  ),
  image2(
    'Bot Medium',
    Colors.orangeAccent,
    _goBotMedium,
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
        onTap: (value) => GameModeInfo.values[value].onTap(context),
        children: GameModeInfo.values.map((image) {
          return GameModeCard(imageInfo: image);
        }).toList(),
      ),
    );
  }
}

class GameModeCard extends StatelessWidget {
  const GameModeCard({required this.imageInfo, super.key});

  final GameModeInfo imageInfo;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: .bottomStart,
    children: <Widget>[
      SizedBox.expand(
        child: Container(
          decoration: BoxDecoration(
            color: imageInfo.color,
            border: Border.all(color: Colors.grey, width: 8),
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
      Padding(
        padding: const .all(18),
        child: Text(
          imageInfo.title,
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
    ],
  );
}
