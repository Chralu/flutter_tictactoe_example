import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

extension WidgetAnimationX on Widget {
  Animate appear({Duration? delay}) => animate(delay: delay).fadeIn().scale();
}
