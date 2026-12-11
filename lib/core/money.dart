import 'package:decimal/decimal.dart';

Decimal divideDecimal(Decimal numerator, Decimal denominator, {int scale = 8}) {
  return (numerator / denominator).toDecimal(scaleOnInfinitePrecision: scale);
}
