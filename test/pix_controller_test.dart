import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/features/pix/application/pix_controller.dart';
import 'package:nobank_app/features/pix/domain/pix_draft.dart';
import 'package:nobank_app/features/banking/data/bank_repository.dart';
import 'package:nobank_app/features/banking/data/memory_bank_api_data_source.dart';
import 'package:nobank_app/core/storage/cache_store.dart';

void main() {
  test('deduplica envio concorrente e preserva a intenção concluída', () async {
    final repository = BankRepository(
      MemoryBankApiDataSource(delay: const Duration(milliseconds: 1)),
      MemoryCacheStore(),
    );
    final controller = PixController(repository);
    final draft = const PixDraft(amount: 1, key: 'a@pix.com').identified();
    final first = controller.send(draft);
    final second = controller.send(draft);
    expect(identical(first, second), isTrue);
    final receipt = await first;
    expect(
      (await controller.send(draft))?.transactionId,
      receipt?.transactionId,
    );
    expect(controller.state, PixSendState.completed);
    final snapshot = await repository.loadSnapshot();
    expect(snapshot.data.account.balanceCents, 144925);
    controller.dispose();
  });

  test('entrada inválida não impede uma intenção posterior válida', () async {
    final repository = BankRepository(
      MemoryBankApiDataSource(),
      MemoryCacheStore(),
    );
    final controller = PixController(repository);
    await controller.send(const PixDraft(amount: 0, key: 'x').identified());
    expect(controller.state, PixSendState.rejected);
    await controller.send(
      const PixDraft(amount: 1, key: 'a@pix.com').identified(),
    );
    expect(controller.state, PixSendState.completed);
    controller.dispose();
  });
}
