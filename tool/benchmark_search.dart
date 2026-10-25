import 'dart:io';
import 'package:nobank_app/models/bank_transaction.dart';
import 'package:nobank_app/features/transactions/application/transaction_search.dart';

void main() {
  final source = List.generate(
    10000,
    (i) => BankTransaction(
      id: '$i',
      title: 'Transação $i',
      category: i.isEven ? 'Pix' : 'Compra',
      occurredAt: DateTime.utc(2026, 10, 25),
      amountCents: 100,
      kind: TransactionKind.expense,
    ),
  );
  final search = TransactionSearch();
  int plain() => source
      .where(
        (item) =>
            item.title.toLowerCase().contains('pix') ||
            item.category.toLowerCase().contains('pix'),
      )
      .length;
  for (var i = 0; i < 100; i++) {
    plain();
    search.find(source, 'pix');
  }
  final clock = Stopwatch()..start();
  var count = 0;
  for (var i = 0; i < 1000; i++) {
    count += plain();
  }
  stdout.writeln('Sem cache: ${clock.elapsedMicroseconds} us; total: $count');
  clock.reset();
  count = 0;
  for (var i = 0; i < 1000; i++) {
    count += search.find(source, 'pix').length;
  }
  stdout.writeln('Com cache: ${clock.elapsedMicroseconds} us; total: $count');
}
