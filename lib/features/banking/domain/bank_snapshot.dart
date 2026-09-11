import '../../../models/account_summary.dart';
import '../../../models/bank_transaction.dart';

class BankSnapshot {
  const BankSnapshot({required this.account, required this.transactions});

  final AccountSummary account;
  final List<BankTransaction> transactions;
}

class DataResult<T> {
  const DataResult(this.data, {required this.isStale});

  final T data;
  final bool isStale;
}
