import 'package:decimal/decimal.dart';
import 'package:o21trade/core/money.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';
import 'package:o21trade/features/portfolio/domain/holding.dart';
import 'package:o21trade/features/portfolio/domain/order.dart';
import 'package:o21trade/features/watchlist/domain/watchlist.dart';

const maxOrderQuantity = 100000;
final maxAddAmount = Decimal.parse('10000000');
final startingCash = Decimal.parse('1000000');

class Portfolio {
  Portfolio({
    required this.cash,
    required this.watchlists,
    required this.holdings,
    required this.orders,
  });

  final Decimal cash;
  final List<Watchlist> watchlists;
  final List<Holding> holdings;
  final List<Order> orders;

  factory Portfolio.fresh() {
    return Portfolio(
      cash: startingCash,
      watchlists: const [],
      holdings: const [],
      orders: const [],
    );
  }

  Holding? holdingFor(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  Order? orderById(String id) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Portfolio copyWith({
    Decimal? cash,
    List<Watchlist>? watchlists,
    List<Holding>? holdings,
    List<Order>? orders,
  }) {
    return Portfolio(
      cash: cash ?? this.cash,
      watchlists: watchlists ?? this.watchlists,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
    );
  }

  Map<String, Object> toJson() => {
    'version': 1,
    'cash': cash.toString(),
    'watchlists': watchlists.map((item) => item.toJson()).toList(),
    'holdings': holdings.map((item) => item.toJson()).toList(),
    'orders': orders.map((item) => item.toJson()).toList(),
  };

  factory Portfolio.fromJson(Object? raw) {
    if (raw is! Map) return Portfolio.fresh();
    final json = raw.map((key, value) => MapEntry(key.toString(), value));
    if (json['version'] != 1) return Portfolio.fresh();
    return Portfolio(
      cash: _decimal(json['cash'], startingCash),
      watchlists: _maps(
        json['watchlists'],
      ).map(Watchlist.fromJson).toList(growable: false),
      holdings: _maps(
        json['holdings'],
      ).map(Holding.fromJson).toList(growable: false),
      orders: _maps(json['orders']).map(Order.fromJson).toList(growable: false),
    );
  }
}

sealed class TradeResult {
  const TradeResult();
}

class TradeSuccess extends TradeResult {
  const TradeSuccess(this.portfolio, {this.referenceId});

  final Portfolio portfolio;
  final String? referenceId;
}

class TradeFailure extends TradeResult {
  const TradeFailure(this.message);

  final String message;
}

abstract final class PortfolioRules {
  static TradeResult createWatchlist(
    Portfolio current,
    String rawName, {
    required String id,
  }) {
    final name = rawName.trim();
    if (name.isEmpty) return const TradeFailure('Enter a name.');
    if (_nameTaken(current, name, exceptId: null)) {
      return const TradeFailure('A watchlist with this name already exists.');
    }
    return TradeSuccess(
      current.copyWith(
        watchlists: [
          ...current.watchlists,
          Watchlist(id: id, name: name, symbols: const []),
        ],
      ),
      referenceId: id,
    );
  }

  static TradeResult renameWatchlist(
    Portfolio current,
    String id,
    String rawName,
  ) {
    final name = rawName.trim();
    if (name.isEmpty) return const TradeFailure('Enter a name.');
    if (_nameTaken(current, name, exceptId: id)) {
      return const TradeFailure('A watchlist with this name already exists.');
    }
    final index = current.watchlists.indexWhere((list) => list.id == id);
    if (index < 0) {
      return const TradeFailure('That watchlist no longer exists.');
    }
    final next = [...current.watchlists];
    next[index] = next[index].copyWith(name: name);
    return TradeSuccess(current.copyWith(watchlists: next));
  }

  static TradeResult deleteWatchlist(Portfolio current, String id) {
    final next = current.watchlists.where((list) => list.id != id).toList();
    if (next.length == current.watchlists.length) {
      return const TradeFailure('That watchlist no longer exists.');
    }
    return TradeSuccess(current.copyWith(watchlists: next));
  }

  static TradeResult addSymbol(Portfolio current, String id, String symbol) {
    if (!StockCatalog.contains(symbol)) {
      return const TradeFailure('Unknown stock.');
    }
    final index = current.watchlists.indexWhere((list) => list.id == id);
    if (index < 0) {
      return const TradeFailure('That watchlist no longer exists.');
    }
    final list = current.watchlists[index];
    if (list.symbols.contains(symbol)) {
      return const TradeFailure('This stock is already in the watchlist.');
    }
    final next = [...current.watchlists];
    next[index] = list.copyWith(symbols: [...list.symbols, symbol]);
    return TradeSuccess(current.copyWith(watchlists: next));
  }

  static TradeResult removeSymbol(Portfolio current, String id, String symbol) {
    final index = current.watchlists.indexWhere((list) => list.id == id);
    if (index < 0) {
      return const TradeFailure('That watchlist no longer exists.');
    }
    final list = current.watchlists[index];
    final next = [...current.watchlists];
    next[index] = list.copyWith(
      symbols: list.symbols.where((item) => item != symbol).toList(),
    );
    return TradeSuccess(current.copyWith(watchlists: next));
  }

  static TradeResult reorder(
    Portfolio current,
    String id,
    int oldIndex,
    int newIndex,
  ) {
    final index = current.watchlists.indexWhere((list) => list.id == id);
    if (index < 0) {
      return const TradeFailure('That watchlist no longer exists.');
    }
    final symbols = [...current.watchlists[index].symbols];
    if (oldIndex < 0 || oldIndex >= symbols.length) {
      return const TradeFailure('Could not reorder that stock.');
    }
    final target = newIndex;
    if (target < 0 || target >= symbols.length) {
      return const TradeFailure('Could not reorder that stock.');
    }
    final symbol = symbols.removeAt(oldIndex);
    symbols.insert(target, symbol);
    final lists = [...current.watchlists];
    lists[index] = lists[index].copyWith(symbols: symbols);
    return TradeSuccess(current.copyWith(watchlists: lists));
  }

  static TradeResult addCash(Portfolio current, String rawAmount) {
    final parsed = _amount(rawAmount);
    if (parsed is TradeFailure) return parsed;
    final amount = (parsed as _Amount).value;
    return TradeSuccess(
      current.copyWith(cash: (current.cash + amount).round(scale: 2)),
    );
  }

  static Decimal? projectedValue(String raw, Decimal ltp) {
    if (quantityError(raw) != null) return null;
    final quantity = int.parse(raw.trim());
    return (ltp.round(scale: 2) * Decimal.fromInt(quantity)).round(scale: 2);
  }

  static String? quantityError(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Enter a quantity.';
    if (trimmed.contains('.') || trimmed.contains(',')) {
      return 'Enter a whole number.';
    }
    final quantity = int.tryParse(trimmed);
    if (quantity == null) return 'Enter a whole number.';
    if (quantity <= 0) return 'Enter a quantity of at least 1.';
    if (quantity > maxOrderQuantity) return 'Quantity is too large.';
    return null;
  }

  static TradeResult inspect({
    required Portfolio current,
    required String symbol,
    required OrderSide side,
    required String rawQuantity,
    required Decimal ltp,
  }) {
    final message = quantityError(rawQuantity);
    if (message != null) return TradeFailure(message);
    return _check(
      current: current,
      symbol: symbol,
      side: side,
      quantity: int.parse(rawQuantity.trim()),
      ltp: ltp,
    );
  }

  static TradeResult place({
    required Portfolio current,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Decimal ltp,
    required DateTime now,
    required String orderId,
  }) {
    final checked = _check(
      current: current,
      symbol: symbol,
      side: side,
      quantity: quantity,
      ltp: ltp,
    );
    if (checked is TradeFailure) return checked;
    final price = ltp.round(scale: 2);
    final value = (price * Decimal.fromInt(quantity)).round(scale: 2);
    final order = Order(
      id: orderId,
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      value: value,
      createdAt: now,
    );
    if (side == OrderSide.buy) {
      return TradeSuccess(
        current.copyWith(
          cash: (current.cash - value).round(scale: 2),
          holdings: _bought(current.holdings, symbol, quantity, price),
          orders: [...current.orders, order],
        ),
        referenceId: orderId,
      );
    }
    return TradeSuccess(
      current.copyWith(
        cash: (current.cash + value).round(scale: 2),
        holdings: _sold(current.holdings, symbol, quantity),
        orders: [...current.orders, order],
      ),
      referenceId: orderId,
    );
  }

  static TradeResult _check({
    required Portfolio current,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Decimal ltp,
  }) {
    if (!StockCatalog.contains(symbol)) {
      return const TradeFailure('Unknown stock.');
    }
    if (quantity <= 0)
      return const TradeFailure('Enter a quantity of at least 1.');
    if (quantity > maxOrderQuantity) {
      return const TradeFailure('Quantity is too large.');
    }
    final price = ltp.round(scale: 2);
    final value = (price * Decimal.fromInt(quantity)).round(scale: 2);
    if (side == OrderSide.buy) {
      if (current.cash < value) return const TradeFailure('Not enough cash.');
      return TradeSuccess(current);
    }
    final held = current.holdingFor(symbol)?.quantity ?? 0;
    if (quantity > held) {
      return TradeFailure('You only hold $held.');
    }
    return TradeSuccess(current);
  }
}

bool _nameTaken(Portfolio current, String name, {required String? exceptId}) {
  final needle = name.toLowerCase();
  for (final list in current.watchlists) {
    if (list.id == exceptId) continue;
    if (list.name.toLowerCase() == needle) return true;
  }
  return false;
}

TradeResult _amount(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const TradeFailure('Enter an amount.');
  final Decimal amount;
  try {
    amount = Decimal.parse(trimmed);
  } on FormatException {
    return const TradeFailure('Enter a valid amount.');
  }
  final rounded = amount.round(scale: 2);
  if (rounded <= Decimal.zero) {
    return const TradeFailure('Enter an amount greater than 0.');
  }
  if (rounded > maxAddAmount) return const TradeFailure('Amount is too large.');
  return _Amount(rounded);
}

class _Amount extends TradeResult {
  const _Amount(this.value);

  final Decimal value;
}

List<Holding> _bought(
  List<Holding> holdings,
  String symbol,
  int quantity,
  Decimal price,
) {
  final next = [...holdings];
  final index = next.indexWhere((holding) => holding.symbol == symbol);
  if (index < 0) {
    next.add(Holding(symbol: symbol, quantity: quantity, averageCost: price));
    return next;
  }
  final old = next[index];
  final totalQty = old.quantity + quantity;
  final average = divideDecimal(
    old.averageCost * Decimal.fromInt(old.quantity) +
        price * Decimal.fromInt(quantity),
    Decimal.fromInt(totalQty),
  );
  next[index] = Holding(
    symbol: symbol,
    quantity: totalQty,
    averageCost: average,
  );
  return next;
}

List<Holding> _sold(List<Holding> holdings, String symbol, int quantity) {
  final next = [...holdings];
  final index = next.indexWhere((holding) => holding.symbol == symbol);
  final old = next[index];
  final remaining = old.quantity - quantity;
  if (remaining == 0) {
    next.removeAt(index);
    return next;
  }
  next[index] = Holding(
    symbol: symbol,
    quantity: remaining,
    averageCost: old.averageCost,
  );
  return next;
}

Decimal _decimal(Object? raw, Decimal fallback) {
  if (raw is! String) return fallback;
  try {
    return Decimal.parse(raw);
  } on FormatException {
    return fallback;
  }
}

List<Map<String, Object?>> _maps(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => item.map((key, value) => MapEntry(key.toString(), value)))
      .toList(growable: false);
}
