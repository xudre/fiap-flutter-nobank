String formatTransactionDate(DateTime value) {
  final local = value.toLocal();
  String two(int part) => part.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}, '
      '${two(local.hour)}:${two(local.minute)}';
}
