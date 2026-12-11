import 'package:decimal/decimal.dart';
import 'package:o21trade/core/money.dart';

class Holding {
  Holding({
    required this.symbol,
    required this.quantity,
    required this.averageCost,
  });

  final String symbol;
  final int quantity;
  final Decimal averageCost;

  Decimal get invested => averageCost * Decimal.fromInt(quantity);

  Decimal currentValue(Decimal ltp) => ltp * Decimal.fromInt(quantity);

  Decimal pnl(Decimal ltp) => currentValue(ltp) - invested;

  Decimal pnlPercent(Decimal ltp) {
    if (invested == Decimal.zero) return Decimal.zero;
    return divideDecimal(pnl(ltp) * Decimal.fromInt(100), invested, scale: 6);
  }

  Map<String, Object> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'averageCost': averageCost.toString(),
  };

  factory Holding.fromJson(Map<String, Object?> json) {
    return Holding(
      symbol: json['symbol'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      averageCost: Decimal.parse(json['averageCost'] as String? ?? '0'),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Holding &&
        other.symbol == symbol &&
        other.quantity == quantity &&
        other.averageCost == averageCost;
  }

  @override
  int get hashCode => Object.hash(symbol, quantity, averageCost);
}

class HoldingsTotals {
  HoldingsTotals({
    required this.invested,
    required this.current,
    required this.pnl,
    required this.pnlPercent,
  });

  final Decimal invested;
  final Decimal current;
  final Decimal pnl;
  final Decimal pnlPercent;

  static final zero = HoldingsTotals(
    invested: Decimal.zero,
    current: Decimal.zero,
    pnl: Decimal.zero,
    pnlPercent: Decimal.zero,
  );

  factory HoldingsTotals.of(
    List<Holding> holdings,
    Map<String, Decimal> prices,
  ) {
    var invested = Decimal.zero;
    var current = Decimal.zero;
    for (final holding in holdings) {
      final ltp = prices[holding.symbol] ?? Decimal.zero;
      invested += holding.invested;
      current += holding.currentValue(ltp);
    }
    final pnl = current - invested;
    final percent = invested == Decimal.zero
        ? Decimal.zero
        : divideDecimal(pnl * Decimal.fromInt(100), invested, scale: 6);
    return HoldingsTotals(
      invested: invested,
      current: current,
      pnl: pnl,
      pnlPercent: percent,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HoldingsTotals &&
        other.invested == invested &&
        other.current == current &&
        other.pnl == pnl &&
        other.pnlPercent == pnlPercent;
  }

  @override
  int get hashCode => Object.hash(invested, current, pnl, pnlPercent);
}
