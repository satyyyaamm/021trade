import 'package:flutter/material.dart';

/// Plays once when first shown. Cards slide up. Icons pop.
class Appear extends StatefulWidget {
  const Appear({
    required this.child,
    this.delay = Duration.zero,
    this.pop = false,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final bool pop;

  static Duration stagger(int index) {
    return Duration(milliseconds: 40 * index.clamp(0, 8));
  }

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.pop ? 420 : 460),
    );
    _curve = CurvedAnimation(
      parent: _motion,
      curve: widget.pop ? Curves.easeOutBack : Curves.easeOutCubic,
    );
    if (widget.delay == Duration.zero) {
      _motion.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _motion.forward();
      });
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value.clamp(0.0, 1.0);
        final scale = widget.pop ? 0.7 + (0.3 * t) : 0.97 + (0.03 * t);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, widget.pop ? 0 : (1 - t) * 14),
            child: Transform.scale(
              scale: widget.pop ? _curve.value.clamp(0.7, 1.08) : scale,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
