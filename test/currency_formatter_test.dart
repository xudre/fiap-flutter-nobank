import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/utils/currency_formatter.dart';

void main() {
  test('formata valores monetários no padrão brasileiro', () {
    expect(formatCurrency(6532.17), 'R\$ 6.532,17');
    expect(formatCurrency(-186.45), '- R\$ 186,45');
  });
}
