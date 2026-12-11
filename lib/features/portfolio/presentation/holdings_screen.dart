import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/app_card.dart';
import 'package:o21trade/core/widgets/empty_view.dart';
import 'package:o21trade/core/widgets/pill_button.dart';
import 'package:o21trade/core/widgets/primary_button.dart';
import 'package:o21trade/core/widgets/stock_row.dart';
import 'package:o21trade/features/portfolio/application/holding_sort.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/routing/routes.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final symbols = ref.watch(holdingsOrderProvider);
    final holdings = {
      for (final holding in ref.watch(
        portfolioProvider.select((portfolio) => portfolio.holdings),
      ))
        holding.symbol: holding,
    };
    final sort = ref.watch(holdingSortProvider);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              tokens.pagePadding,
              tokens.pagePadding,
              tokens.pagePadding,
              tokens.pagePadding + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              const HoldingsSummaryCard(),
              SizedBox(height: tokens.cardGap),
              Wrap(
                spacing: tokens.cardGap,
                runSpacing: tokens.cardGap,
                children: [
                  PillButton(
                    label: _sortLabel(sort, SortKey.pnl, 'P&L'),
                    selected:
                        sort == HoldingSort.pnlDesc ||
                        sort == HoldingSort.pnlAsc,
                    onPressed: () => ref
                        .read(holdingSortProvider.notifier)
                        .choose(SortKey.pnl),
                  ),
                  PillButton(
                    label: _sortLabel(sort, SortKey.symbol, 'Symbol'),
                    selected:
                        sort == HoldingSort.symbolAsc ||
                        sort == HoldingSort.symbolDesc,
                    onPressed: () => ref
                        .read(holdingSortProvider.notifier)
                        .choose(SortKey.symbol),
                  ),
                  PillButton(
                    label: _sortLabel(sort, SortKey.value, 'Value'),
                    selected:
                        sort == HoldingSort.valueDesc ||
                        sort == HoldingSort.valueAsc,
                    onPressed: () => ref
                        .read(holdingSortProvider.notifier)
                        .choose(SortKey.value),
                  ),
                ],
              ),
              SizedBox(height: tokens.cardGap),
              if (symbols.isEmpty)
                const EmptyView(
                  title: 'No holdings yet',
                  body:
                      'Buy a stock from the market or a watchlist. It will show up here.',
                )
              else
                for (var i = 0; i < symbols.length; i++) ...[
                  StockRow(
                    key: ValueKey(symbols[i]),
                    symbol: symbols[i],
                    index: i,
                    holding: holdings[symbols[i]],
                    onTap: () => context.push(Routes.trade(symbols[i])),
                  ),
                  SizedBox(height: tokens.cardGap),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class HoldingsSummaryCard extends ConsumerWidget {
  const HoldingsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final totals = ref.watch(holdingsSummaryProvider);
    final cash = ref.watch(
      portfolioProvider.select((portfolio) => portfolio.cash),
    );
    final tone = totals.pnl > Decimal.zero
        ? tokens.up
        : totals.pnl < Decimal.zero
        ? tokens.down
        : tokens.textSecondary;
    return GradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current value',
            style: text.bodySmall?.copyWith(color: tokens.textPrimary),
          ),
          Text(formatInr(totals.current), style: text.headlineLarge),
          Text(
            '${formatInr(totals.pnl, signed: true)}  ${formatPercent(totals.pnlPercent)}',
            style: text.bodyMedium?.copyWith(color: tone),
          ),
          SizedBox(height: tokens.cardGap),
          Text(
            'Invested ${formatInr(totals.invested)}',
            style: text.bodySmall?.copyWith(color: tokens.textPrimary),
          ),
          SizedBox(height: tokens.cardGap),
          Text('Cash ${formatInr(cash)}', style: text.bodyMedium),
          SizedBox(height: tokens.cardGap),
          PrimaryButton(
            label: 'Add money',
            onPressed: () => _addMoney(context, ref),
          ),
        ],
      ),
    );
  }
}

String _sortLabel(HoldingSort sort, SortKey key, String name) {
  final active = switch (key) {
    SortKey.pnl => sort == HoldingSort.pnlDesc || sort == HoldingSort.pnlAsc,
    SortKey.symbol =>
      sort == HoldingSort.symbolAsc || sort == HoldingSort.symbolDesc,
    SortKey.value =>
      sort == HoldingSort.valueDesc || sort == HoldingSort.valueAsc,
  };
  if (!active) return name;
  final descending = switch (sort) {
    HoldingSort.pnlDesc ||
    HoldingSort.symbolDesc ||
    HoldingSort.valueDesc => true,
    _ => false,
  };
  return descending ? '$name ↓' : '$name ↑';
}

Future<void> _addMoney(BuildContext context, WidgetRef ref) async {
  final amount = await showDialog<String>(
    context: context,
    builder: (context) => const _AddMoneyDialog(),
  );
  if (amount == null || !context.mounted) return;
  final result = await ref.read(portfolioProvider.notifier).addCash(amount);
  if (result.error != null && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result.error!)));
  }
}

class _AddMoneyDialog extends StatefulWidget {
  const _AddMoneyDialog();

  @override
  State<_AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<_AddMoneyDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(tokens.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add fake money',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: tokens.cardGap),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLines: 1,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(hintText: 'Amount'),
                onSubmitted: (value) => Navigator.of(context).pop(value),
              ),
              SizedBox(height: tokens.pagePadding),
              PrimaryButton(
                label: 'Add',
                onPressed: () => Navigator.of(context).pop(_controller.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
