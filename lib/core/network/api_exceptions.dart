import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.data,
    Map<String, List<String>>? errors,
  }) : errors = errors ?? <String, List<String>>{};

  final String message;
  final int? statusCode;
  final dynamic data;
  final Map<String, List<String>> errors;

  bool get isValidationError => statusCode == 422 || errors.isNotEmpty;

  /// Laravel `errors` payload grouped by field.
  Map<String, List<String>> get fieldErrors => errors;

  String get displayMessage {
    if (errors.isNotEmpty) {
      return 'Periksa kembali isian yang ditandai.';
    }

    switch (statusCode) {
      case 400:
        return message.isEmpty ? 'Permintaan tidak dapat diproses.' : message;
      case 401:
        return 'Email atau kata sandi tidak cocok.';
      case 403:
        return 'Akun ini tidak punya akses ke data tersebut.';
      case 404:
        return 'Data yang diminta tidak ditemukan.';
      case 422:
        return message.isEmpty
            ? 'Periksa kembali isian yang ditandai.'
            : message;
      case 500:
        return 'Server FinLog sedang bermasalah. Coba lagi beberapa saat.';
      default:
        return message.isEmpty
            ? 'Terjadi kesalahan yang tidak terduga.'
            : message;
    }
  }

  String? firstError(String field) {
    final values = errors[field];
    if (values == null || values.isEmpty) return null;
    return values.first;
  }

  /// Alias kept for callers that read the field map directly.
  String? firstErrorFor(String field) => firstError(field);

  static ApiException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          message:
              'Tidak dapat terhubung ke server FinLog. Periksa koneksi lalu coba lagi.',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          message:
              'Tidak dapat terhubung ke server FinLog. Periksa koneksi lalu coba lagi.',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.badCertificate:
        return ApiException(
          message: 'Koneksi ke server FinLog tidak aman.',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.cancel:
        return ApiException(message: 'Permintaan dibatalkan.');
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        return ApiException(
          message:
              'Terjadi kesalahan saat menghubungi server FinLog. Coba lagi.',
          statusCode: error.response?.statusCode,
        );
    }
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final data = response?.data;
    String message = '';

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      message = map['message']?.toString() ?? '';
    } else if (data is String) {
      message = data;
    }

    return ApiException(
      message: message,
      statusCode: response?.statusCode,
      data: data,
      errors: parseErrors(data),
    );
  }

  static Map<String, List<String>> parseErrors(dynamic data) {
    if (data is! Map) return <String, List<String>>{};
    final raw = data['errors'];
    if (raw is! Map) return <String, List<String>>{};

    final parsed = <String, List<String>>{};
    raw.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        parsed[field] = value.map((item) => item.toString()).toList();
      } else if (value is String) {
        parsed[field] = <String>[value];
      }
    });
    return parsed;
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
