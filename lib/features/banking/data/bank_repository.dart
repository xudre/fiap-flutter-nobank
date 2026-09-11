import 'dart:convert';

import '../../../core/storage/cache_store.dart';
import '../../../models/account_summary.dart';
import '../../../models/bank_transaction.dart';
import '../../pix/domain/pix_draft.dart';
import '../../pix/domain/pix_receipt.dart';
import '../domain/bank_snapshot.dart';
import 'bank_api_data_source.dart';

class BankRepository {
  BankRepository(this._api, this._cache);

  static const _snapshotKey = 'bank_snapshot_v1';
  static const _receiptPrefix = 'receipt_v1_';

  final BankApiDataSource _api;
  final CacheStore _cache;

  Future<DataResult<BankSnapshot>> loadSnapshot() async {
    try {
      final results = await Future.wait([
        _api.fetchAccount(),
        _api.fetchTransactions(),
      ]);
      final account = AccountSummary.fromJson(
        Map<String, dynamic>.from(results[0] as Map),
      );
      final transactions = (results[1] as List<Map<String, dynamic>>)
          .map(BankTransaction.fromJson)
          .toList();
      final snapshot = BankSnapshot(
        account: account,
        transactions: transactions,
      );
      await _cache.write(
        _snapshotKey,
        jsonEncode({
          'account': account.toJson(),
          'transactions': transactions.map((item) => item.toJson()).toList(),
        }),
      );
      return DataResult(snapshot, isStale: false);
    } catch (error) {
      final cached = await _cache.read(_snapshotKey);
      if (cached == null) rethrow;
      final json = Map<String, dynamic>.from(jsonDecode(cached) as Map);
      final transactionsJson = json['transactions'] as List<dynamic>;
      return DataResult(
        BankSnapshot(
          account: AccountSummary.fromJson(
            Map<String, dynamic>.from(json['account'] as Map),
          ),
          transactions: transactionsJson
              .map(
                (item) => BankTransaction.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(),
        ),
        isStale: true,
      );
    }
  }

  Future<BankTransaction> getTransaction(String id) async {
    try {
      return BankTransaction.fromJson(await _api.fetchTransaction(id));
    } catch (_) {
      final snapshot = await loadSnapshot();
      return snapshot.data.transactions.firstWhere((item) => item.id == id);
    }
  }

  Future<PixReceipt> sendPix(PixDraft draft) async {
    final idempotencyKey =
        '${DateTime.now().microsecondsSinceEpoch}-${draft.amountCents}';
    final receipt = PixReceipt.fromJson(
      await _api.sendPix(draft, idempotencyKey),
    );
    await _cache.write(
      '$_receiptPrefix${receipt.transactionId}',
      jsonEncode(receipt.toJson()),
    );
    return receipt;
  }

  Future<PixReceipt> getReceipt(String transactionId) async {
    try {
      final receipt = PixReceipt.fromJson(
        await _api.fetchReceipt(transactionId),
      );
      await _cache.write(
        '$_receiptPrefix$transactionId',
        jsonEncode(receipt.toJson()),
      );
      return receipt;
    } catch (_) {
      final cached = await _cache.read('$_receiptPrefix$transactionId');
      if (cached == null) rethrow;
      return PixReceipt.fromJson(
        Map<String, dynamic>.from(jsonDecode(cached) as Map),
      );
    }
  }
}
