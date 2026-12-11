import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/core/theme/app_theme.dart';
import 'package:o21trade/core/widgets/app_card.dart';
import 'package:o21trade/core/widgets/empty_view.dart';
import 'package:o21trade/core/widgets/pill_button.dart';
import 'package:o21trade/core/widgets/price_text.dart';
import 'package:o21trade/core/widgets/primary_button.dart';
import 'package:o21trade/features/market/application/market_feed.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/features/portfolio/domain/order.dart';
import 'package:o21trade/features/portfolio/domain/portfolio.dart';
import 'package:o21trade/routing/routes.dart';

class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({required this.symbol, super.key});

  final String symbol;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _quantity = TextEditingController();
  var _side = OrderSide.buy;
  var _submitting = false;
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (!StockCatalog.contains(widget.symbol)) {
      return const Scaffold(
        body: EmptyView(
          title: 'Unknown stock',
          body: 'This symbol is not one of the ten tradable stocks.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.symbol)),
      body: ListView(
        padding: EdgeInsets.all(tokens.pagePadding),
        children: [
          _TicketQuote(symbol: widget.symbol),
          SizedBox(height: tokens.pagePadding),
          Wrap(
            spacing: tokens.cardGap,
            children: [
              PillButton(
                label: 'Buy',
                selected: _side == OrderSide.buy,
                onPressed: () => setState(() => _side = OrderSide.buy),
              ),
              PillButton(
                label: 'Sell',
                selected: _side == OrderSide.sell,
                onPressed: () => setState(() => _side = OrderSide.sell),
              ),
            ],
          ),
          SizedBox(height: tokens.pagePadding),
          TextField(
            controller: _quantity,
            keyboardType: TextInputType.number,
            maxLines: 1,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: 'Quantity',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.listRadius),
                borderSide: BorderSide(color: tokens.lime),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.listRadius),
                borderSide: BorderSide(color: tokens.lime),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.listRadius),
                borderSide: BorderSide(color: tokens.lime),
              ),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          SizedBox(height: tokens.cardGap),
          _TicketOrder(
            symbol: widget.symbol,
            side: _side,
            quantity: _quantity,
            submitting: _submitting,
            error: _error,
            onSubmit: _submit,
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final rawQuantity = _quantity.text.trim();
    final quantityError = PortfolioRules.quantityError(rawQuantity);
    final quote = ref.read(marketFeedProvider).quotes[widget.symbol];
    if (quantityError != null || quote == null) {
      setState(() => _error = quantityError ?? 'Price is unavailable.');
      return;
    }
    final quantity = int.parse(rawQuantity);
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref
        .read(portfolioProvider.notifier)
        .placeOrder(symbol: widget.symbol, side: _side, quantity: quantity);
    if (!mounted) return;
    if (result.error != null || result.referenceId == null) {
      setState(() {
        _submitting = false;
        _error = result.error ?? 'Could not place the order.';
      });
      return;
    }
    context.push(Routes.confirmation(widget.symbol, result.referenceId!));
    setState(() => _submitting = false);
  }
}

class _TicketQuote extends ConsumerWidget {
  const _TicketQuote({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final quote = ref.watch(
      marketFeedProvider.select((state) => state.quotes[symbol]),
    );
    return GradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StockCatalog.nameOf(symbol),
            style: text.bodySmall?.copyWith(color: tokens.textPrimary),
          ),
          if (quote != null) ...[
            PriceText(price: quote.ltp, style: text.headlineLarge),
            Text(
              '${formatInr(quote.change, signed: true)}  ${formatPercent(quote.changePercent)}',
              style: text.bodyMedium?.copyWith(
                color: quote.change > Decimal.zero
                    ? tokens.up
                    : quote.change < Decimal.zero
                    ? tokens.down
                    : tokens.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TicketOrder extends ConsumerWidget {
  const _TicketOrder({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.submitting,
    required this.error,
    required this.onSubmit,
  });

  final String symbol;
  final OrderSide side;
  final TextEditingController quantity;
  final bool submitting;
  final String? error;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(
      marketFeedProvider.select((state) => state.quotes[symbol]),
    );
    ref.watch(portfolioProvider.select((portfolio) => portfolio.cash));
    ref.watch(
      portfolioProvider.select(
        (portfolio) => portfolio.holdingFor(symbol)?.quantity ?? 0,
      ),
    );
    final portfolio = ref.read(portfolioProvider);
    return ListenableBuilder(
      listenable: quantity,
      builder: (context, _) {
        final tokens = context.tokens;
        final text = Theme.of(context).textTheme;
        final held = portfolio.holdingFor(symbol)?.quantity ?? 0;
        final projected = quote == null
            ? null
            : PortfolioRules.projectedValue(quantity.text, quote.ltp);
        final liveError = quote == null
            ? 'Price is unavailable.'
            : PortfolioRules.inspect(
                current: portfolio,
                symbol: symbol,
                side: side,
                rawQuantity: quantity.text,
                ltp: quote.ltp,
              );
        final shownError =
            error ??
            (quantity.text.trim().isEmpty
                ? null
                : liveError is TradeFailure
                ? liveError.message
                : null);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              side == OrderSide.buy
                  ? 'Cash ${formatInr(portfolio.cash)}'
                  : 'Held $held',
              style: text.bodySmall,
            ),
            SizedBox(height: tokens.cardGap),
            Text(
              projected == null
                  ? 'Order value'
                  : 'Order value ${formatInr(projected)}',
              style: text.titleMedium,
            ),
            if (shownError != null) ...[
              SizedBox(height: tokens.cardGap),
              Text(
                shownError,
                style: text.bodyMedium?.copyWith(color: tokens.down),
              ),
            ],
            SizedBox(height: tokens.pagePadding),
            PrimaryButton(
              label: submitting
                  ? 'Submitting'
                  : (side == OrderSide.buy ? 'Buy' : 'Sell'),
              onPressed: submitting || quote == null ? null : onSubmit,
            ),
          ],
        );
      },
    );
  }
}
