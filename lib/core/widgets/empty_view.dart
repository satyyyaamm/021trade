import 'package:flutter/material.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/appear.dart';
import 'package:o21trade/core/widgets/primary_button.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Appear(
      child: Padding(
        padding: EdgeInsets.all(tokens.pagePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            SizedBox(height: tokens.cardGap),
            Text(body, style: text.bodySmall, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              SizedBox(height: tokens.pagePadding),
              PrimaryButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
