import 'dart:convert';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/cache_store.dart';
import '../../../models/account_summary.dart';
import '../../../models/bank_transaction.dart';
import '../../pix/domain/pix_draft.dart';
import '../../pix/domain/pix_receipt.dart';
import '../domain/bank_snapshot.dart';
import '../domain/bank_gateway.dart';
import '../../pix/domain/pix_outcome_unknown.dart';
import 'bank_api_data_source.dart';

export '../../pix/domain/pix_outcome_unknown.dart';

class BankRepository implements BankGateway {
  BankRepository(this._api, this._cache);

  static const _snapshotKey = 'bank_snapshot_v1';
  static const _receiptPrefix = 'receipt_v1_';

  final BankApiDataSource _api;
  final CacheStore _cache;

  @override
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
      await _writeCache(
        _snapshotKey,
        jsonEncode({
          'account': account.toJson(),
          'transactions': transactions.map((item) => item.toJson()).toList(),
        }),
      );
      return DataResult(snapshot, isStale: false);
    } catch (error) {
      if (!_canUseCache(error)) rethrow;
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

  @override
  Future<BankTransaction> getTransaction(String id) async {
    try {
      return BankTransaction.fromJson(await _api.fetchTransaction(id));
    } catch (error) {
      if (!_canUseCache(error)) rethrow;
      final snapshot = await loadSnapshot();
      return snapshot.data.transactions.firstWhere((item) => item.id == id);
    }
  }

  @override
  Future<PixReceipt> sendPix(PixDraft draft) async {
    final idempotencyKey = draft.idempotencyKey;
    if (idempotencyKey == null) {
      throw ArgumentError('Identifique a intenção antes de enviá-la.');
    }
    late final PixReceipt receipt;
    try {
      receipt = PixReceipt.fromJson(await _api.sendPix(draft, idempotencyKey));
    } on ApiException catch (error) {
      final status = error.statusCode;
      final rejected =
          status != null &&
          status >= 400 &&
          status < 500 &&
          status != 408 &&
          status != 429;
      if (rejected) rethrow;
      throw PixOutcomeUnknown(error);
    } catch (error) {
      throw PixOutcomeUnknown(error);
    }
    await _writeCache(
      '$_receiptPrefix${receipt.transactionId}',
      jsonEncode(receipt.toJson()),
    );
    return receipt;
  }

  @override
  Future<PixReceipt> getReceipt(String transactionId) async {
    try {
      final receipt = PixReceipt.fromJson(
        await _api.fetchReceipt(transactionId),
      );
      await _writeCache(
        '$_receiptPrefix$transactionId',
        jsonEncode(receipt.toJson()),
      );
      return receipt;
    } catch (error) {
      if (!_canUseCache(error)) rethrow;
      final cached = await _cache.read('$_receiptPrefix$transactionId');
      if (cached == null) rethrow;
      return PixReceipt.fromJson(
        Map<String, dynamic>.from(jsonDecode(cached) as Map),
      );
    }
  }

  bool _canUseCache(Object error) {
    if (error is! ApiException) return false;
    return error.kind == ApiFailureKind.connection ||
        error.kind == ApiFailureKind.timeout ||
        (error.statusCode != null && error.statusCode! >= 500);
  }

  Future<void> _writeCache(String key, String value) async {
    try {
      await _cache.write(key, value);
    } catch (_) {
      // A cópia local é opcional; ela não desfaz a resposta válida da API.
    }
  }
}
