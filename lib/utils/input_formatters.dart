import 'package:flutter/services.dart';

class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.substring(0, digits.length.clamp(0, 11));
    final buffer = StringBuffer();
    for (var index = 0; index < limited.length; index++) {
      if (index == 3 || index == 6) buffer.write('.');
      if (index == 9) buffer.write('-');
      buffer.write(limited[index]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.substring(0, digits.length.clamp(0, 11));
    final buffer = StringBuffer();
    for (var index = 0; index < limited.length; index++) {
      if (index == 0) buffer.write('(');
      if (index == 2) buffer.write(') ');
      if (index == (limited.length > 10 ? 7 : 6)) buffer.write('-');
      buffer.write(limited[index]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '0,00',
        selection: TextSelection.collapsed(offset: 4),
      );
    }
    final cents = int.parse(digits);
    final value = cents / 100;
    final raw = value.toStringAsFixed(2).replaceAll('.', ',');
    final parts = raw.split(',');
    final groups = <String>[];
    for (var end = parts.first.length; end > 0; end -= 3) {
      final start = (end - 3).clamp(0, end);
      groups.insert(0, parts.first.substring(start, end));
    }
    final formatted = '${groups.join('.')},${parts.last}';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

double parseCurrency(String value) {
  final normalized = value.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(normalized) ?? 0;
}
