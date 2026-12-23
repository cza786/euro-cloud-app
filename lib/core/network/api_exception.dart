import 'package:dio/dio.dart';

/// Unified domain error mapping for EuroCloud ERP API responses.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.code = 'UNKNOWN_ERROR',
    this.statusCode,
  });

  final String message;
  final String code;
  final int? statusCode;

  factory ApiException.fromDioException(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final serverCode = data['code']?.toString() ?? 'API_ERROR';
      final serverMessage = data['message']?.toString();

      switch (serverCode) {
        case 'COMMISSION_CAP_EXCEEDED':
          return ApiException(
            code: serverCode,
            statusCode: status,
            message:
                serverMessage ??
                'Commission cannot exceed the transaction amount.',
          );
        case 'CURRENCY_MISMATCH':
          return ApiException(
            code: serverCode,
            statusCode: status,
            message:
                serverMessage ??
                'Account currency does not match the selected ledger.',
          );
        case 'DEBIT_CREDIT_IMBALANCE':
          return ApiException(
            code: serverCode,
            statusCode: status,
            message:
                serverMessage ??
                'Total debit must equal total credit before posting.',
          );
        case 'SECRET_DEGREE_RESTRICTED':
          return ApiException(
            code: serverCode,
            statusCode: status,
            message:
                serverMessage ??
                'Your role lacks clearance for this confidential account.',
          );
      }

      if (serverMessage != null && serverMessage.isNotEmpty) {
        return ApiException(
          code: serverCode,
          statusCode: status,
          message: serverMessage,
        );
      }
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ApiException(
        code: 'TIMEOUT',
        statusCode: status,
        message: 'Request timed out. Verify network connectivity.',
      ),
      DioExceptionType.connectionError => const ApiException(
        code: 'OFFLINE',
        message: 'Unable to reach EuroCloud servers.',
      ),
      _ => ApiException(
        code: 'HTTP_${status ?? 0}',
        statusCode: status,
        message: error.message ?? 'Unexpected network failure.',
      ),
    };
  }

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}
