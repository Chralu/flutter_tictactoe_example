import 'dart:async';

import 'package:flutter/widgets.dart';

extension BounceOnTouchX on Widget {
  Widget bounceOnTouch() => BounceOnTouch(child: this);
}

class BounceOnTouch extends StatefulWidget {
  const BounceOnTouch({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<BounceOnTouch> createState() => _BounceOnTouchState();
}

class _BounceOnTouchState extends State<BounceOnTouch>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    unawaited(_controller.forward());
  }

  void _onTapUp(_) {
    unawaited(_controller.reverse());
  }

  void _onTapCancel() {
    unawaited(_controller.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.translucent,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
