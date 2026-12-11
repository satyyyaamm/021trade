import 'package:decimal/decimal.dart';

String formatInr(
  Decimal value, {
  bool signed = false,
  int maxFractionDigits = 2,
}) {
  final digits = maxFractionDigits < 2 ? 2 : maxFractionDigits;
  final rounded = value.round(scale: digits);
  final negative = rounded < Decimal.zero;
  final fixed = rounded.abs().toStringAsFixed(digits);
  final pieces = fixed.split('.');
  var fraction = pieces.length > 1 ? pieces[1] : '';
  while (fraction.length > 2 && fraction.endsWith('0')) {
    fraction = fraction.substring(0, fraction.length - 1);
  }
  final grouped = _groupIndian(pieces[0]);
  final number = '$grouped.$fraction';
  if (negative) return '-₹$number';
  if (signed && rounded > Decimal.zero) return '+₹$number';
  return '₹$number';
}

String formatPercent(Decimal percent) {
  final rounded = percent.round(scale: 2);
  final body = rounded.toStringAsFixed(2);
  if (rounded > Decimal.zero) return '+$body%';
  return '$body%';
}

String formatWhen(DateTime time) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '${time.day} ${months[time.month - 1]} $hour:$minute';
}

String _groupIndian(String digits) {
  if (digits.length <= 3) return digits;
  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (head.length > 2) {
    groups.add(head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) groups.add(head);
  return '${groups.reversed.join(',')},$tail';
}
