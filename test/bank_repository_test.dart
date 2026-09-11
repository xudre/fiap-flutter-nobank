import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/storage/cache_store.dart';
import 'package:nobank_app/features/banking/data/bank_repository.dart';
import 'package:nobank_app/features/banking/data/memory_bank_api_data_source.dart';
import 'package:nobank_app/features/pix/domain/pix_draft.dart';

void main() {
  test(
    'usa o cache e sinaliza dados antigos quando a API fica offline',
    () async {
      final api = MemoryBankApiDataSource();
      final repository = BankRepository(api, MemoryCacheStore());

      final online = await repository.loadSnapshot();
      expect(online.isStale, isFalse);
      expect(online.data.account.balanceCents, 145025);

      api.offline = true;
      final cached = await repository.loadSnapshot();
      expect(cached.isStale, isTrue);
      expect(cached.data.transactions, isNotEmpty);
    },
  );

  test(
    'registra o Pix, atualiza o saldo e consulta o comprovante pelo ID',
    () async {
      final repository = BankRepository(
        MemoryBankApiDataSource(),
        MemoryCacheStore(),
      );
      const draft = PixDraft(amount: 150, key: 'joao@pix.com');

      final receipt = await repository.sendPix(draft);
      final snapshot = await repository.loadSnapshot();
      final stored = await repository.getReceipt(receipt.transactionId);

      expect(snapshot.data.account.balanceCents, 130025);
      expect(snapshot.data.transactions.first.id, receipt.transactionId);
      expect(stored.amountCents, 15000);
    },
  );

  test('não altera o saldo quando a API rejeita o Pix', () async {
    final repository = BankRepository(
      MemoryBankApiDataSource(),
      MemoryCacheStore(),
    );
    const draft = PixDraft(amount: 150, key: 'falha@pix.com');

    await expectLater(repository.sendPix(draft), throwsException);
    final snapshot = await repository.loadSnapshot();

    expect(snapshot.data.account.balanceCents, 145025);
  });
}
