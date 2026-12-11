import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:o21trade/features/market/application/market_feed.dart';
import 'package:o21trade/features/portfolio/domain/order.dart';
import 'package:o21trade/features/portfolio/domain/portfolio.dart';
import 'package:o21trade/storage/portfolio_store.dart';

class ActionResult {
  const ActionResult.ok([this.referenceId]) : error = null;

  const ActionResult.error(this.error) : referenceId = null;

  final String? error;
  final String? referenceId;
}

final portfolioStoreProvider = Provider<PortfolioStore>(
  (ref) => PortfolioStore(),
);

final initialPortfolioProvider = Provider<Portfolio>(
  (ref) => Portfolio.fresh(),
);

class PortfolioController extends Notifier<Portfolio> {
  var _sequence = 0;
  var _busy = false;

  @override
  Portfolio build() => ref.watch(initialPortfolioProvider);

  Future<ActionResult> createWatchlist(String name) {
    return _commit(
      (current) => PortfolioRules.createWatchlist(current, name, id: _nextId()),
    );
  }

  Future<ActionResult> renameWatchlist(String id, String name) {
    return _commit(
      (current) => PortfolioRules.renameWatchlist(current, id, name),
    );
  }

  Future<ActionResult> deleteWatchlist(String id) {
    return _commit((current) => PortfolioRules.deleteWatchlist(current, id));
  }

  Future<ActionResult> addSymbol(String id, String symbol) {
    return _commit((current) => PortfolioRules.addSymbol(current, id, symbol));
  }

  Future<ActionResult> removeSymbol(String id, String symbol) {
    return _commit(
      (current) => PortfolioRules.removeSymbol(current, id, symbol),
    );
  }

  Future<ActionResult> reorderWatchlist(String id, int oldIndex, int newIndex) {
    return _commit(
      (current) => PortfolioRules.reorder(current, id, oldIndex, newIndex),
    );
  }

  Future<ActionResult> addCash(String rawAmount) {
    return _commit((current) => PortfolioRules.addCash(current, rawAmount));
  }

  Future<ActionResult> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) {
    final quote = ref.read(marketFeedProvider).quotes[symbol];
    if (quote == null) {
      return Future.value(const ActionResult.error('Unknown stock.'));
    }
    return _commit(
      (current) => PortfolioRules.place(
        current: current,
        symbol: symbol,
        side: side,
        quantity: quantity,
        ltp: quote.ltp,
        now: DateTime.now(),
        orderId: _nextId(),
      ),
    );
  }

  Future<ActionResult> _commit(
    TradeResult Function(Portfolio current) change,
  ) async {
    if (_busy) return const ActionResult.error('Please wait.');
    _busy = true;
    try {
      final result = change(state);
      if (result is TradeFailure) return ActionResult.error(result.message);
      if (result is! TradeSuccess) {
        return const ActionResult.error('Could not update.');
      }
      final previous = state;
      state = result.portfolio;
      final saved = await ref
          .read(portfolioStoreProvider)
          .save(result.portfolio);
      if (!saved) {
        state = previous;
        return const ActionResult.error('Could not save. Try again.');
      }
      return ActionResult.ok(result.referenceId);
    } finally {
      _busy = false;
    }
  }

  String _nextId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';
}

final portfolioProvider = NotifierProvider<PortfolioController, Portfolio>(
  PortfolioController.new,
);
