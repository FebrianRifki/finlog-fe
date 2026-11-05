import 'package:dio/dio.dart';
import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/network/dio_client.dart';
import 'package:finlog_fe/data/models/user_model.dart';

class UserRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<List<UserModel>> fetchUsers() async {
    try {
      final response = await _dio.get(ApiEndpoints.users);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => UserModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> fetchUserById(int id) async {
    try {
      final response = await _dio.get(ApiEndpoints.userById(id));
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

