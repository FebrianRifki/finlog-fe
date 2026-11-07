import 'package:dio/dio.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps Laravel 422 errors to per-field validation messages', () {
    final options = RequestOptions(path: '/register');
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: 422,
        data: <String, dynamic>{
          'message': 'The email has already been taken.',
          'errors': <String, dynamic>{
            'email': <String>['The email has already been taken.'],
            'password': <String>[
              'The password field confirmation does not match.',
            ],
          },
        },
      ),
    );

    final exception = ApiException.fromDioException(error);

    expect(exception.isValidationError, isTrue);
    expect(
        exception.firstErrorFor('email'), 'The email has already been taken.');
    expect(exception.firstErrorFor('unknown'), isNull);
  });

  test('uses direct auth error message without field errors', () {
    final options = RequestOptions(path: '/login');
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: 401,
        data: <String, dynamic>{'message': 'Invalid login credentials'},
      ),
    );

    final exception = ApiException.fromDioException(error);

    expect(exception.message, 'Invalid login credentials');
    expect(exception.fieldErrors, isEmpty);
  });
}
