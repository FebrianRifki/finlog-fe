import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/forms/form_error_state.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/data/models/auth_models.dart';
import 'package:finlog_fe/routes/app_routes.dart';

class LoginController extends GetxController {
  LoginController(this._auth);

  final AuthStore _auth;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController loginController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FormErrorState errors = FormErrorState();

  final RxBool isSubmitting = false.obs;
  final RxBool obscurePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    final notice = _auth.sessionNotice.value;
    if (notice.isNotEmpty) {
      errors.message.value = notice;
      _auth.sessionNotice.value = '';
    }
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    errors.clear();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isSubmitting.value = true;
    try {
      await _auth.login(
        LoginPayload(
          login: loginController.text.trim(),
          password: passwordController.text,
        ),
      );
      Get.offAllNamed(AppRoutes.dashboard);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        errors.applyMessage(
            'Gagal masuk. Periksa nama atau email dan kata sandi. Jika nama sama dengan pengguna lain, gunakan email.');
      } else {
        errors.apply(error);
      }
    } catch (_) {
      errors.applyMessage('Tidak dapat masuk. Coba lagi.');
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    loginController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
