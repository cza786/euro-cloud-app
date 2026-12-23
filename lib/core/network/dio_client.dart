import 'package:dio/dio.dart';
import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/network/api_exception.dart';
import 'package:eurocloud/core/network/auth_interceptor.dart';

/// Shared Dio HTTP client configured with base headers, timeouts, and branch context.
class DioClient {
  DioClient({
    required AuthInterceptor authInterceptor,
    String baseUrl = AppConfig.baseUrl,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: AppConfig.connectTimeout,
           receiveTimeout: AppConfig.receiveTimeout,
           headers: const {
             'Accept': 'application/json',
             'Content-Type': 'application/json',
             'X-App-Version': AppConfig.appVersion,
           },
         ),
       )..interceptors.add(authInterceptor);

  final Dio _dio;

  Dio get raw => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}
