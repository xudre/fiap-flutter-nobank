import '../../../core/network/api_exception.dart';
import '../../pix/domain/pix_draft.dart';
import 'bank_api_data_source.dart';

class MemoryBankApiDataSource implements BankApiDataSource {
  MemoryBankApiDataSource({
    this.delay = Duration.zero,
    this.offline = false,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration delay;
  final DateTime Function() _clock;
  bool offline;
  int _balanceCents = 145025;
  int _sequence = 150;
  final Map<String, Map<String, dynamic>> _receipts = {};
  final Map<String, Map<String, dynamic>> _idempotentResponses = {};
  final List<Map<String, dynamic>> _transactions = [
    {
      'id': 'TX-001',
      'title': 'Salário',
      'category': 'Recebimento',
      'occurredAt': '2026-09-11T11:30:00.000Z',
      'amountCents': 480000,
      'kind': 'income',
      'receiptId': null,
    },
    {
      'id': 'TX-002',
      'title': 'Mercado Bairro',
      'category': 'Alimentação',
      'occurredAt': '2026-09-10T21:42:00.000Z',
      'amountCents': 18645,
      'kind': 'expense',
      'receiptId': null,
    },
    {
      'id': 'TX-003',
      'title': 'Conta de internet',
      'category': 'Serviços',
      'occurredAt': '2026-09-05T13:15:00.000Z',
      'amountCents': 11990,
      'kind': 'expense',
      'receiptId': null,
    },
    {
      'id': 'TX-004',
      'title': 'Transferência recebida',
      'category': 'Pix',
      'occurredAt': '2026-09-04T19:08:00.000Z',
      'amountCents': 25000,
      'kind': 'income',
      'receiptId': null,
    },
  ];

  Future<void> _wait() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (offline) {
      throw const ApiException(
        ApiFailureKind.connection,
        'Não foi possível conectar à API local.',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> fetchAccount() async {
    await _wait();
    return {'holderName': 'Marina', 'balanceCents': _balanceCents};
  }

  @override
  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    await _wait();
    return _transactions
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Future<Map<String, dynamic>> fetchTransaction(String id) async {
    await _wait();
    return Map<String, dynamic>.from(
      _transactions.firstWhere(
        (item) => item['id'] == id,
        orElse: () => throw const ApiException(
          ApiFailureKind.server,
          'Transação não encontrada.',
          statusCode: 404,
        ),
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> fetchReceipt(String transactionId) async {
    await _wait();
    final receipt = _receipts[transactionId];
    if (receipt == null) {
      throw const ApiException(
        ApiFailureKind.server,
        'Comprovante não encontrado.',
        statusCode: 404,
      );
    }
    return Map<String, dynamic>.from(receipt);
  }

  @override
  Future<Map<String, dynamic>> sendPix(
    PixDraft draft,
    String idempotencyKey,
  ) async {
    await _wait();
    final previous = _idempotentResponses[idempotencyKey];
    if (previous != null) return Map<String, dynamic>.from(previous);
    if (draft.key.toLowerCase() == 'falha@pix.com') {
      throw const ApiException(
        ApiFailureKind.server,
        'A transferência foi recusada pela simulação.',
        statusCode: 422,
      );
    }
    if (draft.amountCents <= 0 || draft.amountCents > _balanceCents) {
      throw const ApiException(
        ApiFailureKind.server,
        'Saldo insuficiente.',
        statusCode: 422,
      );
    }
    _sequence += 1;
    final id = 'PIX-20260911-${_sequence.toString().padLeft(4, '0')}';
    final now = _clock().toUtc();
    _balanceCents -= draft.amountCents;
    _transactions.insert(0, {
      'id': id,
      'title': 'Pix para ${draft.recipientName}',
      'category': 'Pix',
      'occurredAt': now.toIso8601String(),
      'amountCents': draft.amountCents,
      'kind': 'expense',
      'receiptId': id,
    });
    final receipt = {
      'transactionId': id,
      'amountCents': draft.amountCents,
      'recipientName': draft.recipientName,
      'institution': draft.institution,
      'account': draft.account,
      'originName': 'Marina Silva',
      'originAccount': 'NoBank · Conta 000123-4',
      'createdAt': now.toIso8601String(),
      'status': 'completed',
    };
    _receipts[id] = receipt;
    _idempotentResponses[idempotencyKey] = receipt;
    return Map<String, dynamic>.from(receipt);
  }
}
