import 'package:dio/dio.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/data/models/api_response.dart';

typedef ApiDataParser<T> = T Function(dynamic data);

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    required ApiDataParser<T> parser,
  }) {
    return _envelope(
      () => _dio.get<dynamic>(path, queryParameters: _cleanQuery(query)),
      parser,
    );
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    required ApiDataParser<T> parser,
  }) {
    return _envelope(
      () => _dio.post<dynamic>(path, data: data),
      parser,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    required ApiDataParser<T> parser,
  }) {
    return _envelope(
      () => _dio.put<dynamic>(path, data: data),
      parser,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    required ApiDataParser<T> parser,
  }) {
    return _envelope(
      () => _dio.patch<dynamic>(path, data: data),
      parser,
    );
  }

  Future<ApiResponse<dynamic>> delete(String path) {
    return _envelope(
      () => _dio.delete<dynamic>(path),
      (data) => data,
    );
  }

  Future<Map<String, dynamic>> getRaw(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: _cleanQuery(query),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<Map<String, dynamic>> postRaw(
    String path, {
    Object? data,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<Map<String, dynamic>> patchRaw(
    String path, {
    Object? data,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<ApiResponse<T>> _envelope<T>(
    Future<Response<dynamic>> Function() send,
    ApiDataParser<T> parser,
  ) async {
    try {
      final response = await send();
      final body = response.data;

      if (body is! Map) {
        throw ApiException(
          message: 'Respons server tidak dikenali.',
          statusCode: response.statusCode,
          data: body,
        );
      }

      final map = Map<String, dynamic>.from(body);
      final success = map['success'] as bool? ??
          (response.statusCode != null && response.statusCode! < 400);
      final message = map['message']?.toString() ?? '';

      if (!success) {
        throw ApiException(
          message: message.isEmpty ? 'Permintaan tidak berhasil.' : message,
          statusCode: response.statusCode,
          data: map,
          errors: ApiException.parseErrors(map),
        );
      }

      return ApiResponse<T>(
        success: true,
        message: message,
        data: parser(map['data']),
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException(message: 'Respons server tidak dikenali.', data: data);
  }

  Map<String, dynamic>? _cleanQuery(Map<String, dynamic>? query) {
    if (query == null) return null;

    final cleaned = <String, dynamic>{};
    query.forEach((key, value) {
      if (value == null) return;
      if (value is String && value.isEmpty) return;
      cleaned[key] = value;
    });

    return cleaned.isEmpty ? null : cleaned;
  }
}
