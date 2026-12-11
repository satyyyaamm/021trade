import 'package:decimal/decimal.dart';

enum OrderSide { buy, sell }

class Order {
  Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.value,
    required this.createdAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Decimal price;
  final Decimal value;
  final DateTime createdAt;

  Map<String, Object> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'price': price.toString(),
    'value': value.toString(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Order.fromJson(Map<String, Object?> json) {
    final sideName = json['side'] as String? ?? OrderSide.buy.name;
    return Order(
      id: json['id'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      side: OrderSide.values.firstWhere(
        (side) => side.name == sideName,
        orElse: () => OrderSide.buy,
      ),
      quantity: json['quantity'] as int? ?? 0,
      price: Decimal.parse(json['price'] as String? ?? '0'),
      value: Decimal.parse(json['value'] as String? ?? '0'),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Order &&
        other.id == id &&
        other.symbol == symbol &&
        other.side == side &&
        other.quantity == quantity &&
        other.price == price &&
        other.value == value &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, symbol, side, quantity, price, value, createdAt);
}
