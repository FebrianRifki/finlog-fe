import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class ApiInterceptors extends Interceptor {
  final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, printTime: true),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i('${options.method} ${options.uri}');

    // Attach auth token when available.
    // Replace with your token retrieval logic (e.g. secure storage).
    const token = String.fromEnvironment('API_TOKEN', defaultValue: '');
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.d('${response.statusCode} ${response.requestOptions.uri}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      '${err.response?.statusCode} ${err.requestOptions.uri}',
      error: err.message,
    );
    super.onError(err, handler);
  }
}

