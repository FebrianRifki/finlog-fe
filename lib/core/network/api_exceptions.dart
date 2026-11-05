import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(
          message: 'Connection timed out',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.sendTimeout:
        return ApiException(
          message: 'Send timeout',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Receive timeout',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.badResponse:
        return _fromStatusCode(
          error.response?.statusCode,
          error.response?.data,
        );
      case DioExceptionType.cancel:
        return ApiException(message: 'Request cancelled');
      case DioExceptionType.connectionError:
        return ApiException(message: 'No internet connection');
      default:
        return ApiException(
          message: 'Unexpected error occurred',
          statusCode: error.response?.statusCode,
        );
    }
  }

  static ApiException _fromStatusCode(int? statusCode, dynamic data) {
    switch (statusCode) {
      case 400:
        return ApiException(
          message: 'Bad request',
          statusCode: statusCode,
          data: data,
        );
      case 401:
        return ApiException(
          message: 'Unauthorized',
          statusCode: statusCode,
          data: data,
        );
      case 403:
        return ApiException(
          message: 'Forbidden',
          statusCode: statusCode,
          data: data,
        );
      case 404:
        return ApiException(
          message: 'Resource not found',
          statusCode: statusCode,
          data: data,
        );
      case 500:
        return ApiException(
          message: 'Internal server error',
          statusCode: statusCode,
          data: data,
        );
      default:
        return ApiException(
          message: 'Server error ($statusCode)',
          statusCode: statusCode,
          data: data,
        );
    }
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

