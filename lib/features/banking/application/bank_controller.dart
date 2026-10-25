import 'package:flutter/foundation.dart';

import '../../../models/account_summary.dart';
import '../../../models/bank_transaction.dart';
import '../domain/bank_gateway.dart';

enum BankLoadState { loading, ready, error }

class BankController extends ChangeNotifier {
  BankController(this._repository, {this.onIncoming});
  final Future<void> Function(BankTransaction)? onIncoming;
  final Set<String> _knownIds = {};
  bool _loadedOnce = false;

  final BankGateway _repository;

  BankLoadState _state = BankLoadState.loading;
  AccountSummary? _account;
  List<BankTransaction> _transactions = const [];
  bool _isStale = false;
  String? _errorMessage;

  BankLoadState get state => _state;
  AccountSummary? get account => _account;
  List<BankTransaction> get transactions => _transactions;
  bool get isStale => _isStale;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _state = BankLoadState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _repository.loadSnapshot();
      final incoming = _loadedOnce && !result.isStale
          ? result.data.transactions
                .where(
                  (item) =>
                      !_knownIds.contains(item.id) &&
                      item.kind == TransactionKind.income &&
                      item.category == 'Pix',
                )
                .toList()
          : <BankTransaction>[];
      _knownIds.addAll(result.data.transactions.map((item) => item.id));
      _loadedOnce = true;
      _account = result.data.account;
      _transactions = result.data.transactions;
      _isStale = result.isStale;
      _state = BankLoadState.ready;
      for (final item in incoming) {
        try {
          await onIncoming?.call(item);
        } catch (_) {
          // Uma entrega opcional não invalida o snapshot confirmado.
        }
      }
    } catch (_) {
      _state = BankLoadState.error;
      _errorMessage = 'Não foi possível carregar os dados da conta.';
    }
    notifyListeners();
  }
}
