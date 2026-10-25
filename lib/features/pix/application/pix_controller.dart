import 'package:flutter/foundation.dart';
import '../../banking/domain/bank_gateway.dart';
import '../domain/pix_draft.dart';
import '../domain/pix_outcome_unknown.dart';
import '../domain/pix_receipt.dart';
import '../domain/pix_rules.dart';

enum PixSendState { idle, sending, completed, rejected, unknown }

class PixController extends ChangeNotifier {
  PixController(this._bank, {this.onResult});
  final Future<void> Function(PixDraft, PixSendState, PixReceipt?)? onResult;
  final BankGateway _bank;
  PixSendState _state = PixSendState.idle;
  Future<PixReceipt?>? _pending;
  PixDraft? _draft;
  PixReceipt? _receipt;
  bool _disposed = false;
  PixSendState get state => _state;
  PixReceipt? get receipt => _receipt;

  Future<PixReceipt?> send(PixDraft draft) {
    if (_pending != null) return _pending!;
    if (draft.idempotencyKey != null &&
        _draft?.idempotencyKey == draft.idempotencyKey &&
        _state == PixSendState.completed) {
      return Future.value(_receipt);
    }
    _draft = draft;
    _pending = Future<PixReceipt?>.microtask(() => _send(draft));
    return _pending!;
  }

  Future<PixReceipt?> _send(PixDraft draft) async {
    _state = PixSendState.sending;
    _receipt = null;
    _publish();
    try {
      final error = PixRules.validate(draft);
      if (error != null) throw ArgumentError(error);
      _receipt = await _bank.sendPix(draft);
      _state = PixSendState.completed;
    } on PixOutcomeUnknown {
      _state = PixSendState.unknown;
    } catch (_) {
      _state = PixSendState.rejected;
    } finally {
      _publish();
    }
    try {
      await onResult?.call(draft, _state, _receipt);
    } catch (_) {
      // Uma falha de notificação não altera o resultado financeiro simulado.
    } finally {
      _pending = null;
    }
    return _receipt;
  }

  void _publish() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
