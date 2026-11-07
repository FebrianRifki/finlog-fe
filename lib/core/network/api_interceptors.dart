import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

typedef TokenProvider = String? Function();
typedef UnauthorizedCallback = void Function();

class ApiInterceptors extends Interceptor {
  ApiInterceptors({
    required this.tokenProvider,
    this.onUnauthorized,
  });

  final TokenProvider tokenProvider;
  final UnauthorizedCallback? onUnauthorized;

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i('${options.method} ${options.uri}');

    final token = tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    _logger.d('${response.statusCode} ${response.requestOptions.uri}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      '${err.response?.statusCode} ${err.requestOptions.uri}',
      error: err.message,
    );

    final path = err.requestOptions.path;
    final isAuthAttempt = path.endsWith('/login') || path.endsWith('/register');

    if (err.response?.statusCode == 401 && !isAuthAttempt) {
      onUnauthorized?.call();
    }

    super.onError(err, handler);
  }
}
