import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/models/bank_transaction.dart';
import 'package:nobank_app/features/transactions/application/transaction_search.dart';

void main() {
  test('invalida cache por consulta e substituição do snapshot', () {
    final first = [
      BankTransaction(
        id: '1',
        title: 'Mercado',
        category: 'Pix',
        occurredAt: DateTime.utc(2026),
        amountCents: 100,
        kind: TransactionKind.expense,
      ),
    ];
    final search = TransactionSearch();
    final result = search.find(first, 'PIX');
    expect(result.length, 1);
    expect(identical(result, search.find(first, ' pix ')), isTrue);
    expect(search.find(first, 'ausente'), isEmpty);
    expect(search.find([], 'pix'), isEmpty);
    expect(search.find(first, ''), same(first));
  });
}
