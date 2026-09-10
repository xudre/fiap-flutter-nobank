import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/utils/input_formatters.dart';

void main() {
  test('formata CPF durante a digitação', () {
    final result = CpfInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '52998224725'),
    );
    expect(result.text, '529.982.247-25');
  });

  test('formata e converte valor monetário', () {
    final result = CurrencyInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '15000'),
    );
    expect(result.text, '150,00');
    expect(parseCurrency(result.text), 150);
  });
}
