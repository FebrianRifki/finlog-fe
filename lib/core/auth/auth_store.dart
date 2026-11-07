import 'package:get/get.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/storage/token_storage.dart';
import 'package:finlog_fe/data/models/auth_models.dart';
import 'package:finlog_fe/data/models/user_model.dart';
import 'package:finlog_fe/data/repositories/auth_api.dart';
import 'package:finlog_fe/routes/app_routes.dart';

class AuthStore extends GetxService {
  AuthStore(this._api);

  final AuthApi _api;

  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxBool isAuthenticated = false.obs;
  final RxBool isRestoring = true.obs;
  final RxString sessionNotice = ''.obs;

  bool _restoring = false;
  bool _loggingOut = false;

  Future<void> restoreSession() async {
    _restoring = true;
    isRestoring.value = true;

    try {
      final token = TokenStorage.instance.token;
      if (token == null || token.isEmpty) {
        isAuthenticated.value = false;
        return;
      }

      final cached = TokenStorage.instance.readCachedUser();
      if (cached != null) {
        user.value = cached;
        isAuthenticated.value = true;
      }

      try {
        final fresh = await _api.me();
        user.value = fresh;
        isAuthenticated.value = true;
        await TokenStorage.instance.saveUser(fresh);
      } on ApiException catch (error) {
        if (error.statusCode == 401) {
          await _clearSession();
        } else if (cached == null) {
          isAuthenticated.value = false;
          sessionNotice.value = error.displayMessage;
        }
      }
    } finally {
      _restoring = false;
      isRestoring.value = false;
    }
  }

  Future<void> login(LoginPayload payload) async {
    final session = await _api.login(payload);
    await _applySession(session);
  }

  Future<void> register(RegisterPayload payload) async {
    final session = await _api.register(payload);
    await _applySession(session);
  }

  Future<void> refreshMe() async {
    final fresh = await _api.me();
    user.value = fresh;
    isAuthenticated.value = true;
    await TokenStorage.instance.saveUser(fresh);
  }

  Future<void> logout() async {
    _loggingOut = true;
    try {
      await _api.logout();
    } on ApiException catch (_) {
      // The local session is cleared even when the server call fails.
    } finally {
      await _clearSession();
      _loggingOut = false;
    }
  }

  Future<void> handleUnauthorized() async {
    await _clearSession();
    if (_restoring || _loggingOut) return;

    sessionNotice.value = 'Sesi berakhir. Masuk kembali untuk melanjutkan.';
    if (Get.currentRoute != AppRoutes.login &&
        Get.currentRoute != AppRoutes.register) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> _applySession(AuthSession session) async {
    await TokenStorage.instance.saveSession(
      token: session.accessToken,
      user: session.user,
    );
    user.value = session.user;
    isAuthenticated.value = true;
    sessionNotice.value = '';
  }

  Future<void> _clearSession() async {
    await TokenStorage.instance.clear();
    user.value = null;
    isAuthenticated.value = false;
  }
}
