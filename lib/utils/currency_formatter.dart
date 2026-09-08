String formatCurrency(double value) {
  final parts = value.abs().toStringAsFixed(2).split('.');
  final digits = parts.first;
  final groups = <String>[];

  for (var end = digits.length; end > 0; end -= 3) {
    final start = end - 3 < 0 ? 0 : end - 3;
    groups.insert(0, digits.substring(start, end));
  }

  final sign = value < 0 ? '- ' : '';
  return '${sign}R\$ ${groups.join('.')},${parts.last}';
}
