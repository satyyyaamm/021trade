import 'package:decimal/decimal.dart';
import 'package:o21trade/core/money.dart';

abstract final class StockCatalog {
  static const symbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'ITC',
    'LT',
    'BHARTIARTL',
    'AXISBANK',
  ];

  static const names = {
    'RELIANCE': 'Reliance Industries',
    'TCS': 'Tata Consultancy Services',
    'INFY': 'Infosys',
    'HDFCBANK': 'HDFC Bank',
    'ICICIBANK': 'ICICI Bank',
    'SBIN': 'State Bank of India',
    'ITC': 'ITC',
    'LT': 'Larsen & Toubro',
    'BHARTIARTL': 'Bharti Airtel',
    'AXISBANK': 'Axis Bank',
  };

  static final seeds = {
    'RELIANCE': Decimal.parse('2450.00'),
    'TCS': Decimal.parse('4150.00'),
    'INFY': Decimal.parse('1850.00'),
    'HDFCBANK': Decimal.parse('1680.00'),
    'ICICIBANK': Decimal.parse('1290.00'),
    'SBIN': Decimal.parse('810.00'),
    'ITC': Decimal.parse('470.00'),
    'LT': Decimal.parse('3550.00'),
    'BHARTIARTL': Decimal.parse('1620.00'),
    'AXISBANK': Decimal.parse('1080.00'),
  };

  static bool contains(String symbol) => seeds.containsKey(symbol);

  static String nameOf(String symbol) => names[symbol] ?? symbol;

  static Decimal seedOf(String symbol) => seeds[symbol] ?? Decimal.zero;
}

Decimal stepPrice(Decimal price, int steps) {
  final tick = Decimal.parse('0.05');
  final floor = Decimal.parse('1.00');
  final next = price + tick * Decimal.fromInt(steps);
  if (next <= floor) return floor;
  final snapped = divideDecimal(next, tick, scale: 4).round() * tick;
  if (snapped <= floor) return floor;
  return snapped.round(scale: 2);
}
