import 'dart:math';

import 'package:flutter/material.dart';

/// Round clip from view center.
class CircleClipper extends CustomClipper<Path> {
  CircleClipper({required this.size, super.reclip});

  final double size;

  @override
  Path getClip(Size clipSize) {
    final path = Path()
      ..addArc(
        Rect.fromCenter(
          center: Offset(
            clipSize.width / 2,
            clipSize.height / 2,
          ),
          width: size,
          height: size,
        ),
        0,
        2 * pi,
      );
    return path;
  }

  @override
  bool shouldReclip(covariant CircleClipper oldClipper) {
    return size != oldClipper.size;
  }
}
