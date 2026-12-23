import 'package:dio/dio.dart';

/// Injects JWT bearer token and active branch/valuation currency context headers.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenReader,
    required this.branchIdReader,
    required this.valuationCurrencyReader,
    this.onRefreshToken,
  });

  final Future<String?> Function() tokenReader;
  final String Function() branchIdReader;
  final String Function() valuationCurrencyReader;
  final Future<String?> Function()? onRefreshToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenReader();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['X-EuroCloud-Branch'] = branchIdReader();
    options.headers['X-EuroCloud-Valuation'] = valuationCurrencyReader();
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;
    if (status == 401 && !alreadyRetried && onRefreshToken != null) {
      final refreshed = await onRefreshToken!();
      if (refreshed != null && refreshed.isNotEmpty) {
        final req = err.requestOptions;
        req.extra['_retried'] = true;
        req.headers['Authorization'] = 'Bearer $refreshed';
        final dio = Dio(BaseOptions(baseUrl: req.baseUrl));
        try {
          final response = await dio.fetch<dynamic>(req);
          handler.resolve(response);
          return;
        } on DioException catch (retryErr) {
          handler.next(retryErr);
          return;
        }
      }
    }
    handler.next(err);
  }
}
