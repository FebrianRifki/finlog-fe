import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/models/auth_models.dart';
import 'package:finlog_fe/data/models/json_utils.dart';
import 'package:finlog_fe/data/models/user_model.dart';

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<AuthSession> register(RegisterPayload payload) async {
    final json = await _client.postRaw(
      ApiEndpoints.register,
      data: payload.toJson(),
    );
    return AuthSession.fromJson(json);
  }

  Future<AuthSession> login(LoginPayload payload) async {
    final json = await _client.postRaw(
      ApiEndpoints.login,
      data: payload.toJson(),
    );
    return AuthSession.fromJson(json);
  }

  Future<UserModel> me() async {
    final json = await _client.getRaw(ApiEndpoints.me);
    final userJson = parseMap(json['user']);
    if (userJson == null) {
      throw const FormatException('Respons profil tanpa data pengguna.');
    }
    return UserModel.fromJson(userJson);
  }

  Future<String> logout() async {
    final json = await _client.postRaw(ApiEndpoints.logout);
    return json['message']?.toString() ?? 'Berhasil keluar.';
  }
}
