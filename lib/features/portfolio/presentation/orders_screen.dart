import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/app_card.dart';
import 'package:o21trade/core/widgets/appear.dart';
import 'package:o21trade/core/widgets/empty_view.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/features/portfolio/domain/order.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final orders = ref
        .watch(portfolioProvider.select((portfolio) => portfolio.orders))
        .reversed
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(tokens.pagePadding),
          child: Text(
            'Orders',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? const EmptyView(
                  title: 'No orders yet',
                  body: 'A buy or sell from the ticket is saved here.',
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    tokens.pagePadding,
                    0,
                    tokens.pagePadding,
                    tokens.pagePadding + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: orders.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: tokens.cardGap),
                  itemBuilder: (context, index) => _OrderCard(
                    key: ValueKey(orders[index].id),
                    order: orders[index],
                    index: index,
                  ),
                ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.index, super.key});

  final Order order;
  final int index;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final side = order.side == OrderSide.buy ? 'Buy' : 'Sell';
    final tone = order.side == OrderSide.buy ? tokens.up : tokens.down;
    return AppCard(
      appearDelay: Appear.stagger(index),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.symbol, style: text.titleMedium),
                Text(
                  '$side  ${order.quantity} @ ${formatInr(order.price)}',
                  style: text.bodySmall,
                ),
                Text(
                  formatWhen(order.createdAt.toLocal()),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(side, style: text.bodyMedium?.copyWith(color: tone)),
              Text(formatInr(order.value), style: text.titleMedium),
            ],
          ),
        ],
      ),
    );
  }
}
