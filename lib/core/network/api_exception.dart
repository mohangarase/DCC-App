import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  factory ApiException.fromDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return ApiException(data['message'] as String, statusCode);
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timed out. Please check your internet.', statusCode);
      case DioExceptionType.connectionError:
        return ApiException('Unable to reach DCC server. Ensure backend is running.', statusCode);
      default:
        return ApiException(error.message ?? 'Something went wrong', statusCode);
    }
  }

  @override
  String toString() => message;
}
