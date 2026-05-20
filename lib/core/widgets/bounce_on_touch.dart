import 'dart:async';

import 'package:flutter/widgets.dart';

extension BounceOnTouchX on Widget {
  Widget bounceOnTouch() => BounceOnTouch(
    debounce: const Duration(milliseconds: 50),
    child: this,
  );
}

class BounceOnTouch extends StatefulWidget {
  const BounceOnTouch({
    required this.debounce,
    required this.child,
    super.key,
  });

  final Widget child;
  final Duration debounce;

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

  bool isAnimating = false;
  void _animate() {
    isAnimating = true;
    unawaited(
      Future.delayed(widget.debounce, () async {
        if (!isAnimating) return;
        await _controller.forward();
      }),
    );
  }

  void _cancelAnimation() {
    isAnimating = false;
    unawaited(_controller.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _animate(),
      onTapUp: (_) => _cancelAnimation(),
      onTapCancel: _cancelAnimation,
      behavior: HitTestBehavior.translucent,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
