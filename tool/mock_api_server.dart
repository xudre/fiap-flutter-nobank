import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

final _state = MockBankState();

Future<void> main(List<String> arguments) async {
  final router = Router()
    ..post('/v1/testing/incoming', _incoming)
    ..get('/v1/account', _account)
    ..get('/v1/transactions', _transactions)
    ..get('/v1/transactions/<id>', _transaction)
    ..post('/v1/pix', _sendPix)
    ..get('/v1/receipts/<id>', _receipt);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_cors())
      .addHandler((request) {
        if (request.method == 'OPTIONS') return Response.ok('');
        return router.call(request);
      });

  final server = await shelf_io.serve(
    handler,
    InternetAddress.loopbackIPv4,
    8080,
  );
  stdout.writeln(
    'NoBank mock API em http://${server.address.host}:${server.port}',
  );
}

Future<Response> _incoming(Request request) async {
  final body = Map<String, dynamic>.from(
    jsonDecode(await request.readAsString()) as Map,
  );
  final cents = body['amountCents'];
  if (cents is! int || cents <= 0) {
    return _json({
      'message': 'Informe amountCents inteiro e positivo.',
    }, status: 400);
  }
  _state.sequence += 1;
  final id = '${_state._instanceId}-INCOMING-${_state.sequence}';
  _state.balanceCents += cents;
  final item = {
    'id': id,
    'title': 'Pix recebido de João Silva',
    'category': 'Pix',
    'occurredAt': DateTime.now().toUtc().toIso8601String(),
    'amountCents': cents,
    'kind': 'income',
    'receiptId': null,
  };
  _state.transactions.insert(0, item);
  return _json(item, status: 201);
}

Future<Response> _account(Request request) async {
  final scenario = await _scenario(request);
  if (scenario != null) return scenario;
  return _json({'holderName': 'Marina', 'balanceCents': _state.balanceCents});
}

Future<Response> _transactions(Request request) async {
  final scenario = await _scenario(request);
  if (scenario != null) return scenario;
  if (request.headers['x-debug-scenario'] == 'empty') return _json([]);
  return _json(_state.transactions);
}

Future<Response> _transaction(Request request, String id) async {
  final scenario = await _scenario(request);
  if (scenario != null) return scenario;
  final item = _state.transactions
      .where((value) => value['id'] == id)
      .firstOrNull;
  return item == null
      ? _json({'message': 'Transação não encontrada.'}, status: 404)
      : _json(item);
}

Future<Response> _receipt(Request request, String id) async {
  final scenario = await _scenario(request);
  if (scenario != null) return scenario;
  final receipt = _state.receipts[id];
  return receipt == null
      ? _json({'message': 'Comprovante não encontrado.'}, status: 404)
      : _json(receipt);
}

Future<Response> _sendPix(Request request) async {
  final scenario = await _scenario(request);
  if (scenario != null) return scenario;
  final idempotencyKey = request.headers['idempotency-key'];
  if (idempotencyKey == null || idempotencyKey.isEmpty) {
    return _json({'message': 'Idempotency-Key é obrigatório.'}, status: 400);
  }
  final body = Map<String, dynamic>.from(
    jsonDecode(await request.readAsString()) as Map,
  );
  final previous = _state.idempotentResponses[idempotencyKey];
  if (previous != null) return _json(previous);
  final amountCents = body['amountCents'] as int? ?? 0;
  final key = (body['key'] as String? ?? '').toLowerCase();
  if (key == 'falha@pix.com') {
    return _json({
      'message': 'A transferência foi recusada pela simulação.',
    }, status: 422);
  }
  if (amountCents <= 0 || amountCents > _state.balanceCents) {
    return _json({'message': 'Saldo insuficiente.'}, status: 422);
  }

  final receipt = _state.registerPix(body);
  _state.idempotentResponses[idempotencyKey] = receipt;
  return _json(receipt, status: 201);
}

Future<Response?> _scenario(Request request) async {
  switch (request.headers['x-debug-scenario']) {
    case 'offline':
      return _json({
        'message': 'Serviço temporariamente indisponível.',
      }, status: 503);
    case 'error':
      return _json({'message': 'Erro controlado da API mock.'}, status: 500);
    case 'slow':
      await Future<void>.delayed(const Duration(seconds: 6));
  }
  return null;
}

Response _json(Object body, {int status = 200}) {
  return Response(
    status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

Middleware _cors() {
  const headers = {
    'access-control-allow-origin': '*',
    'access-control-allow-methods': 'GET, POST, OPTIONS',
    'access-control-allow-headers':
        'Origin, Content-Type, Accept, Idempotency-Key, X-NoBank-Client, X-Debug-Scenario',
  };
  return (innerHandler) => (request) async {
    final response = await innerHandler(request);
    return response.change(headers: {...response.headers, ...headers});
  };
}

class MockBankState {
  final String _instanceId = DateTime.now().microsecondsSinceEpoch.toString();
  int balanceCents = 145025;
  int sequence = 150;
  final Map<String, Map<String, dynamic>> receipts = {};
  final Map<String, Map<String, dynamic>> idempotentResponses = {};
  final List<Map<String, dynamic>> transactions = [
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

  Map<String, dynamic> registerPix(Map<String, dynamic> body) {
    sequence += 1;
    final id = 'PIX-$_instanceId-${sequence.toString().padLeft(4, '0')}';
    final now = DateTime.now().toUtc();
    final amountCents = body['amountCents'] as int;
    balanceCents -= amountCents;
    transactions.insert(0, {
      'id': id,
      'title': 'Pix para ${body['recipientName']}',
      'category': 'Pix',
      'occurredAt': now.toIso8601String(),
      'amountCents': amountCents,
      'kind': 'expense',
      'receiptId': id,
    });
    final receipt = <String, dynamic>{
      'transactionId': id,
      'amountCents': amountCents,
      'recipientName': body['recipientName'],
      'institution': body['institution'],
      'account': body['account'],
      'originName': 'Marina Silva',
      'originAccount': 'NoBank · Conta 000123-4',
      'createdAt': now.toIso8601String(),
      'status': 'completed',
    };
    receipts[id] = receipt;
    return receipt;
  }
}
