import 'package:flutter/material.dart';
import 'package:o21trade/core/theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(tokens.buttonHeight);
    return SizedBox(
      width: double.infinity,
      height: tokens.buttonHeight,
      child: Material(
        color: enabled ? tokens.buttonFill : tokens.listCard,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: enabled ? tokens.buttonLabel : tokens.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
