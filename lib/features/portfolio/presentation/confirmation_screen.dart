import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/app_card.dart';
import 'package:o21trade/core/widgets/empty_view.dart';
import 'package:o21trade/core/widgets/primary_button.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/features/portfolio/domain/order.dart';
import 'package:o21trade/routing/routes.dart';

class ConfirmationScreen extends ConsumerWidget {
  const ConfirmationScreen({
    required this.symbol,
    required this.orderId,
    super.key,
  });

  final String symbol;
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final order = ref.watch(
      portfolioProvider.select((portfolio) => portfolio.orderById(orderId)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Order placed')),
      body: Padding(
        padding: EdgeInsets.all(tokens.pagePadding),
        child: order == null
            ? const EmptyView(
                title: 'Order not found',
                body: 'This confirmation does not match a saved order.',
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(symbol, style: text.headlineSmall),
                        SizedBox(height: tokens.cardGap),
                        Text(
                          order.side == OrderSide.buy ? 'Bought' : 'Sold',
                          style: text.bodyMedium,
                        ),
                        Text(
                          '${order.quantity} @ ${formatInr(order.price)}',
                          style: text.headlineSmall,
                        ),
                        SizedBox(height: tokens.cardGap),
                        Text(
                          'Value ${formatInr(order.value)}',
                          style: text.bodyMedium,
                        ),
                        Text(
                          formatWhen(order.createdAt.toLocal()),
                          style: text.bodySmall?.copyWith(
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    label: 'View holdings',
                    onPressed: () => context.go(Routes.holdings),
                  ),
                ],
              ),
      ),
    );
  }
}
