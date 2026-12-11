import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:o21trade/core/format.dart';
import 'package:o21trade/features/market/domain/stock_catalog.dart';
import 'package:o21trade/features/portfolio/domain/order.dart';
import 'package:o21trade/features/portfolio/domain/portfolio.dart';

void main() {
  Portfolio fresh() => Portfolio.fresh();

  test('formats rupees with Indian grouping', () {
    expect(formatInr(Decimal.parse('22670.23')), '₹22,670.23');
    expect(formatInr(Decimal.parse('1000000')), '₹10,00,000.00');
    expect(formatInr(Decimal.parse('1234567.8')), '₹12,34,567.80');
    expect(formatInr(Decimal.parse('-500')), '-₹500.00');
    expect(
      formatInr(Decimal.parse('100.075'), maxFractionDigits: 4),
      '₹100.075',
    );
    expect(formatPercent(Decimal.parse('2.1')), '+2.10%');
    expect(formatPercent(Decimal.parse('-0.5')), '-0.50%');
  });

  test('buy spends cash and a second buy updates the average', () {
    final first = PortfolioRules.place(
      current: fresh(),
      symbol: 'RELIANCE',
      side: OrderSide.buy,
      quantity: 10,
      ltp: Decimal.parse('2450'),
      now: DateTime.utc(2026, 12, 11),
      orderId: 'a',
    );
    expect(first, isA<TradeSuccess>());
    final afterFirst = (first as TradeSuccess).portfolio;
    expect(afterFirst.cash, Decimal.parse('975500.00'));
    expect(afterFirst.holdings.single.quantity, 10);
    expect(afterFirst.holdings.single.averageCost, Decimal.parse('2450.00'));

    final second = PortfolioRules.place(
      current: afterFirst,
      symbol: 'RELIANCE',
      side: OrderSide.buy,
      quantity: 10,
      ltp: Decimal.parse('2550'),
      now: DateTime.utc(2026, 12, 11, 1),
      orderId: 'b',
    );
    final afterSecond = (second as TradeSuccess).portfolio;
    expect(afterSecond.cash, Decimal.parse('950000.00'));
    expect(afterSecond.holdings.single.quantity, 20);
    expect(afterSecond.holdings.single.averageCost, Decimal.parse('2500'));
    expect(afterSecond.orders, hasLength(2));
  });

  test('order value stays exact in paise', () {
    final result = PortfolioRules.place(
      current: fresh(),
      symbol: 'ITC',
      side: OrderSide.buy,
      quantity: 3,
      ltp: Decimal.parse('100.05'),
      now: DateTime.utc(2026),
      orderId: 'c',
    );
    final portfolio = (result as TradeSuccess).portfolio;
    expect(portfolio.orders.single.value, Decimal.parse('300.15'));
    expect(portfolio.cash, Decimal.parse('999699.85'));
  });

  test('sell returns cash at the sale price and keeps the average', () {
    final bought =
        (PortfolioRules.place(
                  current: fresh(),
                  symbol: 'TCS',
                  side: OrderSide.buy,
                  quantity: 10,
                  ltp: Decimal.parse('100'),
                  now: DateTime.utc(2026),
                  orderId: 'd',
                )
                as TradeSuccess)
            .portfolio;
    final sold = PortfolioRules.place(
      current: bought,
      symbol: 'TCS',
      side: OrderSide.sell,
      quantity: 4,
      ltp: Decimal.parse('140'),
      now: DateTime.utc(2026, 1, 2),
      orderId: 'e',
    );
    final portfolio = (sold as TradeSuccess).portfolio;
    expect(portfolio.cash, Decimal.parse('999560.00'));
    expect(portfolio.holdings.single.quantity, 6);
    expect(portfolio.holdings.single.averageCost, Decimal.parse('100.00'));

    final closed = PortfolioRules.place(
      current: portfolio,
      symbol: 'TCS',
      side: OrderSide.sell,
      quantity: 6,
      ltp: Decimal.parse('90'),
      now: DateTime.utc(2026, 1, 3),
      orderId: 'f',
    );
    expect((closed as TradeSuccess).portfolio.holdings, isEmpty);
    expect(closed.portfolio.cash, Decimal.parse('1000100.00'));
  });

  test('rejects overspending, overselling, and bad quantities', () {
    final account = fresh();
    expect(
      (PortfolioRules.place(
                current: account,
                symbol: 'LT',
                side: OrderSide.buy,
                quantity: 100000,
                ltp: Decimal.parse('3550'),
                now: DateTime.utc(2026),
                orderId: 'g',
              )
              as TradeFailure)
          .message,
      'Not enough cash.',
    );
    expect(
      (PortfolioRules.place(
                current: account,
                symbol: 'LT',
                side: OrderSide.sell,
                quantity: 1,
                ltp: Decimal.parse('3550'),
                now: DateTime.utc(2026),
                orderId: 'h',
              )
              as TradeFailure)
          .message,
      'You only hold 0.',
    );
    expect(
      PortfolioRules.quantityError('0'),
      'Enter a quantity of at least 1.',
    );
    expect(
      PortfolioRules.quantityError('-2'),
      'Enter a quantity of at least 1.',
    );
    expect(PortfolioRules.quantityError('1.5'), 'Enter a whole number.');
  });

  test('a symbol can be on two watchlists and only once on each', () {
    final created =
        PortfolioRules.createWatchlist(fresh(), 'Long term', id: 'w1')
            as TradeSuccess;
    final second =
        PortfolioRules.createWatchlist(created.portfolio, 'Trades', id: 'w2')
            as TradeSuccess;
    final added =
        PortfolioRules.addSymbol(second.portfolio, 'w1', 'INFY')
            as TradeSuccess;
    final also =
        PortfolioRules.addSymbol(added.portfolio, 'w2', 'INFY') as TradeSuccess;
    expect(also.portfolio.watchlists.first.symbols, ['INFY']);
    expect(also.portfolio.watchlists.last.symbols, ['INFY']);
    expect(
      PortfolioRules.addSymbol(also.portfolio, 'w1', 'INFY'),
      isA<TradeFailure>(),
    );
  });

  test('portfolio json keeps cash, holdings, and orders', () {
    final placed =
        (PortfolioRules.place(
                  current: fresh(),
                  symbol: 'SBIN',
                  side: OrderSide.buy,
                  quantity: 2,
                  ltp: Decimal.parse('810'),
                  now: DateTime.utc(2026, 5, 1, 9, 30),
                  orderId: 'order-1',
                )
                as TradeSuccess)
            .portfolio;
    final restored = Portfolio.fromJson(placed.toJson());
    expect(restored.cash, placed.cash);
    expect(restored.holdings.single.symbol, 'SBIN');
    expect(restored.holdings.single.quantity, 2);
    expect(restored.orders.single.id, 'order-1');
    expect(restored.orders.single.value, Decimal.parse('1620.00'));
  });

  test('prices stay on the five-paise tick and above one rupee', () {
    expect(stepPrice(Decimal.parse('100'), 1), Decimal.parse('100.05'));
    expect(stepPrice(Decimal.parse('1.00'), -3), Decimal.parse('1.00'));
    expect(StockCatalog.symbols, hasLength(10));
  });
}
