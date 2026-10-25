import '../../../models/bank_transaction.dart';
import '../../pix/domain/pix_draft.dart';
import '../../pix/domain/pix_receipt.dart';
import 'bank_snapshot.dart';

abstract interface class BankGateway {
  Future<DataResult<BankSnapshot>> loadSnapshot();
  Future<BankTransaction> getTransaction(String id);
  Future<PixReceipt> sendPix(PixDraft draft);
  Future<PixReceipt> getReceipt(String transactionId);
}
