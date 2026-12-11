import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/app_card.dart';
import 'package:o21trade/core/widgets/appear.dart';
import 'package:o21trade/core/widgets/price_text.dart';
import 'package:o21trade/features/market/application/market_feed.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';
import 'package:o21trade/features/portfolio/domain/holding.dart';

class StockRow extends ConsumerWidget {
  const StockRow({
    required this.symbol,
    this.holding,
    this.onTap,
    this.index = 0,
    super.key,
  });

  final String symbol;
  final Holding? holding;
  final VoidCallback? onTap;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(
      marketFeedProvider.select((state) => state.quotes[symbol]),
    );
    if (quote == null) return const SizedBox.shrink();
    final tokens = context.tokens;
    final held = holding;
    return RepaintBoundary(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: held == null
              ? tokens.rowHeight
              : tokens.rowHeight + tokens.cardGap,
        ),
        child: AppCard(
          appearDelay: Appear.stagger(index),
          onTap: onTap,
          child: Row(
            children: [
              _Mark(symbol: symbol, index: index),
              SizedBox(width: tokens.cardGap),
              Expanded(
                child: held == null
                    ? _QuoteCopy(symbol: symbol)
                    : _HoldingCopy(holding: held),
              ),
              SizedBox(width: tokens.cardGap),
              Flexible(
                child: held == null
                    ? _QuoteFigures(
                        quoteChange: quote.change,
                        ltp: quote.ltp,
                        percent: quote.changePercent,
                      )
                    : _HoldingFigures(holding: held, ltp: quote.ltp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.symbol, required this.index});

  final String symbol;
  final int index;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Appear(
      pop: true,
      delay: Appear.stagger(index),
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: tokens.page, shape: BoxShape.circle),
        child: Text(
          symbol.substring(0, 1),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: tokens.lime),
        ),
      ),
    );
  }
}

class _QuoteCopy extends StatelessWidget {
  const _QuoteCopy({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          symbol,
          style: text.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          StockCatalog.nameOf(symbol),
          style: text.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _HoldingCopy extends StatelessWidget {
  const _HoldingCopy({required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(holding.symbol, style: text.titleMedium),
        Text(
          '${holding.quantity} @ ${formatInr(holding.averageCost, maxFractionDigits: 4)}',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _QuoteFigures extends StatelessWidget {
  const _QuoteFigures({
    required this.quoteChange,
    required this.ltp,
    required this.percent,
  });

  final Decimal quoteChange;
  final Decimal ltp;
  final Decimal percent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tone = _tone(context, quoteChange);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PriceText(price: ltp, style: text.titleMedium),
        Text(
          formatInr(quoteChange, signed: true),
          style: text.bodySmall?.copyWith(color: tone),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          formatPercent(percent),
          style: text.bodySmall?.copyWith(color: tone),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _HoldingFigures extends StatelessWidget {
  const _HoldingFigures({required this.holding, required this.ltp});

  final Holding holding;
  final Decimal ltp;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pnl = holding.pnl(ltp);
    final tone = _tone(context, pnl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PriceText(price: ltp, style: text.titleMedium),
        Text(
          formatInr(holding.currentValue(ltp)),
          style: text.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          formatInr(pnl, signed: true),
          style: text.bodySmall?.copyWith(color: tone),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          formatPercent(holding.pnlPercent(ltp)),
          style: text.bodySmall?.copyWith(color: tone),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

Color _tone(BuildContext context, Decimal value) {
  final tokens = context.tokens;
  if (value > Decimal.zero) return tokens.up;
  if (value < Decimal.zero) return tokens.down;
  return tokens.textSecondary;
}
