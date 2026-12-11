import 'package:flutter/material.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/appear.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.appearDelay = Duration.zero,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Duration appearDelay;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.listRadius);
    return Appear(
      delay: appearDelay,
      child: Material(
        color: tokens.listCard,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.pagePadding,
              vertical: tokens.cardGap,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GradientCard extends StatelessWidget {
  const GradientCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Appear(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: tokens.heroGradient,
          borderRadius: BorderRadius.circular(tokens.heroRadius),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.pagePadding),
          child: child,
        ),
      ),
    );
  }
}
