import 'pix_draft.dart';
import '../../../utils/validators.dart';

abstract final class PixRules {
  static String? validate(PixDraft draft) {
    if (!draft.amount.isFinite || draft.amountCents <= 0) {
      return 'Informe um valor maior que zero.';
    }
    return Validators.pixKey(draft.key);
  }
}
