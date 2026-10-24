import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:nobank_app/core/storage/cache_store.dart';
import 'package:nobank_app/features/banking/data/bank_repository.dart';
import 'package:nobank_app/features/banking/data/memory_bank_api_data_source.dart';
import 'package:nobank_app/features/pix/presentation/pix_result_page.dart';

void main() {
  testWidgets('consulta inexistente termina em erro recuperável', (
    tester,
  ) async {
    final repository = BankRepository(
      MemoryBankApiDataSource(),
      MemoryCacheStore(),
    );
    await tester.pumpWidget(
      Provider.value(
        value: repository,
        child: const MaterialApp(
          home: PixResultPage.success(transactionId: 'inexistente'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Não foi possível consultar o resultado da transação.'),
      findsOneWidget,
    );
    expect(find.text('Pix enviado!'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
