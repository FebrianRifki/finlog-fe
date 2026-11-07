import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/forms/form_error_state.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/data/models/auth_models.dart';
import 'package:finlog_fe/routes/app_routes.dart';

class RegisterController extends GetxController {
  RegisterController(this._auth);

  final AuthStore _auth;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmationController = TextEditingController();
  final FormErrorState errors = FormErrorState();

  final RxBool isSubmitting = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmation = true.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmationVisibility() {
    obscureConfirmation.value = !obscureConfirmation.value;
  }

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    errors.clear();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isSubmitting.value = true;
    try {
      await _auth.register(
        RegisterPayload(
          name: nameController.text.trim(),
          email: emailController.text.trim().toLowerCase(),
          password: passwordController.text,
          passwordConfirmation: confirmationController.text,
        ),
      );
      Get.offAllNamed(AppRoutes.dashboard);
    } on ApiException catch (error) {
      errors.apply(error);
    } catch (_) {
      errors.applyMessage('Tidak dapat membuat akun. Coba lagi.');
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmationController.dispose();
    super.onClose();
  }
}
