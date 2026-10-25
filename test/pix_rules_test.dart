import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/features/pix/domain/pix_draft.dart';
import 'package:nobank_app/features/pix/domain/pix_rules.dart';

void main() {
  test('rejeita ausência de valor e valor não finito antes da rede', () {
    for (final amount in [0.0, -1.0, double.nan, double.infinity]) {
      expect(
        PixRules.validate(PixDraft(amount: amount, key: 'a@b.com')),
        isNotNull,
      );
    }
    expect(
      PixRules.validate(const PixDraft(amount: 1, key: 'a@b.com')),
      isNull,
    );
  });
}
