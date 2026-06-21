// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import '../errors/exceptions.dart';

class DioClient {
  late final Dio _dio;

  DioClient({String baseUrl = 'http://localhost:8080/api/v1'}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.addAll([
      LogInterceptor(requestBody: true, responseBody: true),
      InterceptorsWrapper(
        onError: (DioException e, handler) {
          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout) {
            throw const NetworkException(message: 'Connection timeout');
          }
          throw ServerException(
            message: e.response?.data?['message'] ?? 'Server error',
            statusCode: e.response?.statusCode,
          );
        },
      ),
    ]);
  }

  Dio get dio => _dio;
}
