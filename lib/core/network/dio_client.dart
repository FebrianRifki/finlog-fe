import 'package:dio/dio.dart';

import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_interceptors.dart';
import 'package:finlog_fe/core/storage/token_storage.dart';

class DioClient {
  DioClient._();

  static final DioClient instance = DioClient._();

  UnauthorizedCallback? onUnauthorized;

  late final Dio dio = _createDio();

  Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      ApiInterceptors(
        tokenProvider: () => TokenStorage.instance.token,
        onUnauthorized: () {
          TokenStorage.instance.clear();
          onUnauthorized?.call();
        },
      ),
    );

    return dio;
  }
}
