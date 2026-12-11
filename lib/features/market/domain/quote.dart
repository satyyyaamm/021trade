import 'package:decimal/decimal.dart';
import 'package:o21trade/core/money.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';

class Quote {
  Quote({
    required this.symbol,
    required this.ltp,
    required this.previous,
    required this.reference,
  });

  final String symbol;
  final Decimal ltp;
  final Decimal previous;
  final Decimal reference;

  factory Quote.seed(String symbol, Decimal price) {
    return Quote(symbol: symbol, ltp: price, previous: price, reference: price);
  }

  Decimal get change => ltp - reference;

  Decimal get changePercent {
    if (reference == Decimal.zero) return Decimal.zero;
    return divideDecimal(change * Decimal.fromInt(100), reference, scale: 6);
  }

  Quote moveTo(Decimal next) {
    return Quote(
      symbol: symbol,
      ltp: next,
      previous: ltp,
      reference: reference,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Quote &&
        other.symbol == symbol &&
        other.ltp == ltp &&
        other.previous == previous &&
        other.reference == reference;
  }

  @override
  int get hashCode => Object.hash(symbol, ltp, previous, reference);
}

class MarketState {
  MarketState(Map<String, Quote> quotes) : quotes = Map.unmodifiable(quotes);

  final Map<String, Quote> quotes;

  factory MarketState.initial() {
    return MarketState({
      for (final symbol in StockCatalog.symbols)
        symbol: Quote.seed(symbol, StockCatalog.seedOf(symbol)),
    });
  }

  MarketState replace(Quote quote) {
    return MarketState({...quotes, quote.symbol: quote});
  }

  @override
  bool operator ==(Object other) {
    if (other is! MarketState || other.quotes.length != quotes.length) {
      return false;
    }
    for (final entry in quotes.entries) {
      if (other.quotes[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(
    quotes.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
