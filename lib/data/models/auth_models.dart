import 'json_utils.dart';
import 'user_model.dart';

class AuthSession {
  const AuthSession({
    required this.message,
    required this.user,
    required this.accessToken,
    required this.tokenType,
  });

  final String message;
  final UserModel user;
  final String accessToken;
  final String tokenType;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final userJson = parseMap(json['user']);
    if (userJson == null) {
      throw const FormatException('Respons autentikasi tanpa data pengguna.');
    }

    return AuthSession(
      message: parseString(json['message']),
      user: UserModel.fromJson(userJson),
      accessToken: parseString(json['access_token']),
      tokenType: parseString(json['token_type'], fallback: 'Bearer'),
    );
  }
}

class RegisterPayload {
  const RegisterPayload({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });

  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }
}

class LoginPayload {
  const LoginPayload({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'email': email,
      'password': password,
    };
  }
}
