import 'package:flutter/material.dart';
import 'package:o21trade/core/theme/app_theme.dart';

class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.pillHeight);
    return Material(
      color: selected ? tokens.lime : tokens.listCard,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.pillHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.pagePadding),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? tokens.buttonLabel : tokens.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
