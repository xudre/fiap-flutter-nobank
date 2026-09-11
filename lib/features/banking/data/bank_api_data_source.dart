import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../pix/domain/pix_draft.dart';

abstract interface class BankApiDataSource {
  Future<Map<String, dynamic>> fetchAccount();
  Future<List<Map<String, dynamic>>> fetchTransactions();
  Future<Map<String, dynamic>> fetchTransaction(String id);
  Future<Map<String, dynamic>> fetchReceipt(String transactionId);
  Future<Map<String, dynamic>> sendPix(PixDraft draft, String idempotencyKey);
}

class DioBankApiDataSource implements BankApiDataSource {
  DioBankApiDataSource({
    String baseUrl = 'http://localhost:8080/v1',
    String? scenario,
  }) : _dio =
           Dio(
               BaseOptions(
                 baseUrl: baseUrl,
                 connectTimeout: const Duration(seconds: 4),
                 receiveTimeout: const Duration(seconds: 4),
                 sendTimeout: const Duration(seconds: 4),
                 headers: {
                   'Accept': 'application/json',
                   'X-NoBank-Client': 'web-chapter-6',
                   'X-Debug-Scenario': ?scenario,
                 },
               ),
             )
             ..interceptors.add(
               InterceptorsWrapper(
                 onRequest: (options, handler) {
                   options.extra['startedAt'] = DateTime.now();
                   handler.next(options);
                 },
               ),
             );

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> fetchAccount() => _getMap('/account');

  @override
  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    try {
      final response = await _dio.get<List<dynamic>>('/transactions');
      return response.data!
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (_) {
      throw const ApiException(
        ApiFailureKind.invalidData,
        'A API devolveu uma lista de transações inválida.',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> fetchTransaction(String id) =>
      _getMap('/transactions/$id');

  @override
  Future<Map<String, dynamic>> fetchReceipt(String transactionId) =>
      _getMap('/receipts/$transactionId');

  @override
  Future<Map<String, dynamic>> sendPix(
    PixDraft draft,
    String idempotencyKey,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pix',
        data: draft.toJson(),
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      );
      return Map<String, dynamic>.from(response.data!);
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(path);
      return Map<String, dynamic>.from(response.data!);
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (_) {
      throw const ApiException(
        ApiFailureKind.invalidData,
        'A API devolveu dados em formato inesperado.',
      );
    }
  }

  ApiException _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        ApiFailureKind.timeout,
        'A resposta demorou mais que o esperado.',
      );
    }
    if (error.type == DioExceptionType.connectionError) {
      return const ApiException(
        ApiFailureKind.connection,
        'Não foi possível conectar à API local.',
      );
    }
    if (statusCode != null) {
      final data = error.response?.data;
      final message = data is Map && data['message'] is String
          ? data['message'] as String
          : 'A API não conseguiu concluir a operação.';
      return ApiException(
        ApiFailureKind.server,
        message,
        statusCode: statusCode,
      );
    }
    return const ApiException(
      ApiFailureKind.unknown,
      'Ocorreu um erro inesperado ao consultar a API.',
    );
  }
}
