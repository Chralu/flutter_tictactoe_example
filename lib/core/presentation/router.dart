import 'dart:math';

import 'package:flutter/material.dart';
import 'package:tictactoe/core/presentation/widgets/circle.clipper.dart';

class TicTacToeRouteBuilders {
  /// Creates a route transition builder from the clipeer
  static PageRoute<T> circleClip<T>({
    required Widget Function(BuildContext context) builder,
  }) => PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) =>
        Material(child: builder(context)),
    transitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (animation.isCompleted) return child;
      final size = MediaQuery.of(context).size;

      final tween = Tween<double>(
        begin: 0,
        end: max(size.width, size.height),
      );
      return AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final size = tween.evaluate(animation);
          return ClipPath(
            clipper: CircleClipper(size: size),
            child: child,
          );
        },
        child: child,
      );
    },
  );
}
