import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/storage/preferences_store.dart';
import 'package:nobank_app/features/cards/data/card_repository.dart';
import 'package:nobank_app/features/cards/application/card_controller.dart';

class _FailingPreferences extends MemoryPreferencesStore {
  @override
  Future<void> writeBool(String key, bool value) async =>
      throw StateError('Gravação indisponível');
}

void main() {
  test(
    'restaura bloqueio e mantém a revelação como estado transitório',
    () async {
      final repository = CardRepository(MemoryPreferencesStore());
      final card = CardController(repository);
      card.toggleVisibility();
      expect(card.visible, isTrue);
      expect(await card.setFrozen(true), isTrue);
      final restored = CardController(
        repository,
        initiallyFrozen: await repository.loadFrozen(),
      );
      expect(restored.frozen, isTrue);
      expect(restored.visible, isFalse);
      expect(await restored.setFrozen(false), isTrue);
      expect(await repository.loadFrozen(), isFalse);
      card.dispose();
      restored.dispose();
    },
  );

  test(
    'falha de persistência conserva o estado anterior e informa erro',
    () async {
      final card = CardController(CardRepository(_FailingPreferences()));
      expect(await card.setFrozen(true), isFalse);
      expect(card.frozen, isFalse);
      expect(card.errorMessage, isNotNull);
      card.dispose();
    },
  );
}
