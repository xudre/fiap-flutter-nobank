import 'package:flutter/foundation.dart';

import '../../../models/account_summary.dart';
import '../../../models/bank_transaction.dart';
import '../data/bank_repository.dart';

enum BankLoadState { loading, ready, error }

class BankController extends ChangeNotifier {
  BankController(this._repository);

  final BankRepository _repository;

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
      _account = result.data.account;
      _transactions = result.data.transactions;
      _isStale = result.isStale;
      _state = BankLoadState.ready;
    } catch (_) {
      _state = BankLoadState.error;
      _errorMessage = 'Não foi possível carregar os dados da conta.';
    }
    notifyListeners();
  }
}
