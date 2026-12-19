/// Money formatting shared by every screen so amounts always read the same.
///
/// `formatMoney(12345.5)` -> `GH₵ 12,345.50`
String formatMoney(double amount, {int decimals = 2}) {
  final negative = amount < 0;
  final fixed = amount.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final digits = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final grouped = parts.length > 1 ? '$buffer.${parts[1]}' : buffer.toString();
  return '${negative ? '-' : ''}GH₵ $grouped';
}
