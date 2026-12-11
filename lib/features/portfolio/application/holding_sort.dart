import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:o21trade/features/market/application/market_feed.dart';
import 'package:o21trade/features/market/domain/quote.dart';
import 'package:o21trade/features/portfolio/application/portfolio_controller.dart';
import 'package:o21trade/features/portfolio/domain/holding.dart';

enum HoldingSort { pnlDesc, pnlAsc, symbolAsc, symbolDesc, valueDesc, valueAsc }

enum SortKey { pnl, symbol, value }

class HoldingSortController extends Notifier<HoldingSort> {
  @override
  HoldingSort build() => HoldingSort.pnlDesc;

  void choose(SortKey key) {
    state = switch (key) {
      SortKey.pnl =>
        state == HoldingSort.pnlDesc ? HoldingSort.pnlAsc : HoldingSort.pnlDesc,
      SortKey.symbol =>
        state == HoldingSort.symbolAsc
            ? HoldingSort.symbolDesc
            : HoldingSort.symbolAsc,
      SortKey.value =>
        state == HoldingSort.valueDesc
            ? HoldingSort.valueAsc
            : HoldingSort.valueDesc,
    };
  }
}

final holdingSortProvider =
    NotifierProvider<HoldingSortController, HoldingSort>(
      HoldingSortController.new,
    );

class HoldingsOrderController extends Notifier<List<String>> {
  Timer? _timer;

  @override
  List<String> build() {
    _timer?.cancel();
    ref.onDispose(() => _timer?.cancel());
    ref.listen(portfolioProvider, (_, _) => _publish());
    ref.listen(holdingSortProvider, (_, _) => _publish());
    _timer = Timer.periodic(
      const Duration(milliseconds: 300),
      (_) => _publish(),
    );
    return _sorted();
  }

  void _publish() {
    final next = _sorted();
    if (_same(state, next)) return;
    state = next;
  }

  List<String> _sorted() {
    final holdings = [...ref.read(portfolioProvider).holdings];
    final quotes = ref.read(marketFeedProvider).quotes;
    final sort = ref.read(holdingSortProvider);
    holdings.sort((a, b) {
      final compared = _compare(a, b, quotes, sort);
      if (compared != 0) return compared;
      return a.symbol.compareTo(b.symbol);
    });
    return holdings.map((holding) => holding.symbol).toList(growable: false);
  }
}

final holdingsOrderProvider =
    NotifierProvider<HoldingsOrderController, List<String>>(
      HoldingsOrderController.new,
    );

final holdingsSummaryProvider = Provider<HoldingsTotals>((ref) {
  final holdings = ref.watch(
    portfolioProvider.select((portfolio) => portfolio.holdings),
  );
  final quotes = ref.watch(marketFeedProvider.select((state) => state.quotes));
  return HoldingsTotals.of(holdings, {
    for (final holding in holdings)
      holding.symbol: quotes[holding.symbol]?.ltp ?? Decimal.zero,
  });
});

bool _same(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

int _compare(
  Holding a,
  Holding b,
  Map<String, Quote> quotes,
  HoldingSort sort,
) {
  final aLtp = quotes[a.symbol]?.ltp ?? Decimal.zero;
  final bLtp = quotes[b.symbol]?.ltp ?? Decimal.zero;
  return switch (sort) {
    HoldingSort.pnlDesc => b.pnl(bLtp).compareTo(a.pnl(aLtp)),
    HoldingSort.pnlAsc => a.pnl(aLtp).compareTo(b.pnl(bLtp)),
    HoldingSort.symbolAsc => a.symbol.compareTo(b.symbol),
    HoldingSort.symbolDesc => b.symbol.compareTo(a.symbol),
    HoldingSort.valueDesc =>
      b.currentValue(bLtp).compareTo(a.currentValue(aLtp)),
    HoldingSort.valueAsc =>
      a.currentValue(aLtp).compareTo(b.currentValue(bLtp)),
  };
}
