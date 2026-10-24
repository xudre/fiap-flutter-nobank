import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/network/api_exception.dart';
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
      final draft = const PixDraft(
        amount: 150,
        key: 'joao@pix.com',
      ).identified();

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
    final draft = const PixDraft(
      amount: 150,
      key: 'falha@pix.com',
    ).identified();

    await expectLater(repository.sendPix(draft), throwsException);
    final snapshot = await repository.loadSnapshot();

    expect(snapshot.data.account.balanceCents, 145025);
  });
  test('reenvia a mesma intenção sem duplicar o débito', () async {
    final repository = BankRepository(
      MemoryBankApiDataSource(),
      MemoryCacheStore(),
    );
    final draft = const PixDraft(amount: 150, key: 'joao@pix.com').identified();
    final first = await repository.sendPix(draft);
    final repeated = await repository.sendPix(draft);
    final snapshot = await repository.loadSnapshot();
    expect(repeated.transactionId, first.transactionId);
    expect(snapshot.data.account.balanceCents, 130025);
    expect(
      snapshot.data.transactions.where((t) => t.id == first.transactionId),
      hasLength(1),
    );
  });

  test(
    'resposta perdida não é rejeição e o reenvio conserva a chave',
    () async {
      final repository = BankRepository(_LostReplyApi(), MemoryCacheStore());
      final draft = const PixDraft(
        amount: 150,
        key: 'joao@pix.com',
      ).identified();
      await expectLater(
        repository.sendPix(draft),
        throwsA(isA<PixOutcomeUnknown>()),
      );
      final receipt = await repository.sendPix(draft);
      final snapshot = await repository.loadSnapshot();
      expect(receipt.amountCents, 15000);
      expect(snapshot.data.account.balanceCents, 130025);
    },
  );

  test(
    'falha do cache não transforma confirmação remota em rejeição',
    () async {
      final repository = BankRepository(
        MemoryBankApiDataSource(),
        _UnavailableCache(),
      );
      final draft = const PixDraft(
        amount: 150,
        key: 'joao@pix.com',
      ).identified();
      final receipt = await repository.sendPix(draft);
      final snapshot = await repository.loadSnapshot();
      expect(receipt.amountCents, 15000);
      expect(snapshot.isStale, isFalse);
      expect(snapshot.data.account.balanceCents, 130025);
    },
  );
}

class _LostReplyApi extends MemoryBankApiDataSource {
  bool _loseNext = true;

  @override
  Future<Map<String, dynamic>> sendPix(
    PixDraft draft,
    String idempotencyKey,
  ) async {
    final receipt = await super.sendPix(draft, idempotencyKey);
    if (_loseNext) {
      _loseNext = false;
      throw const ApiException(
        ApiFailureKind.timeout,
        'Resposta perdida após o registro.',
      );
    }
    return receipt;
  }
}

class _UnavailableCache implements CacheStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('Cache indisponível.');
}
