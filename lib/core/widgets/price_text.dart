import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/core/theme/app_theme.dart';

class PriceText extends StatefulWidget {
  const PriceText({
    required this.price,
    required this.style,
    this.signed = false,
    super.key,
  });

  final Decimal price;
  final TextStyle? style;
  final bool signed;

  @override
  State<PriceText> createState() => _PriceTextState();
}

class _PriceTextState extends State<PriceText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _rose = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void didUpdateWidget(PriceText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.price == oldWidget.price) return;
    _rose = widget.price > oldWidget.price;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final base = widget.style?.color ?? tokens.textPrimary;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final flash = _rose ? tokens.up : tokens.down;
        final color = Color.lerp(flash, base, _controller.value) ?? base;
        return Text(
          formatInr(widget.price, signed: widget.signed),
          style: widget.style?.copyWith(color: color),
        );
      },
    );
  }
}
