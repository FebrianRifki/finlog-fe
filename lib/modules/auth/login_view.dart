import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/forms/form_validators.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/modules/auth/login_controller.dart';
import 'package:finlog_fe/modules/auth/widgets/auth_scaffold.dart';
import 'package:finlog_fe/routes/app_routes.dart';
import 'package:finlog_fe/shared/widgets/app_text_field.dart';
import 'package:finlog_fe/shared/widgets/form_error_banner.dart';
import 'package:finlog_fe/shared/widgets/primary_button.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Masuk ke FinLog',
      description: 'Lihat sisa uang dan catat transaksi harianmu.',
      form: AutofillGroup(
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Obx(
                () => AppTextField(
                  label: 'Username atau Email',
                  leading: Icons.person_outline_rounded,
                  hint: 'Nama terdaftar atau email',
                  controller: controller.loginController,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.username],
                  errorText: controller.errors['login'],
                  validator: (value) =>
                      FormValidators.name(value, label: 'Username atau Email'),
                  onChanged: (_) => controller.errors.clearField('login'),
                ),
              ),
              const SizedBox(height: 18),
              Obx(
                () => AppTextField(
                  label: 'Kata sandi',
                  leading: Icons.lock_outline_rounded,
                  hint: 'Masukkan kata sandi',
                  controller: controller.passwordController,
                  obscureText: controller.obscurePassword.value,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.password],
                  errorText: controller.errors['password'],
                  validator: (value) =>
                      FormValidators.required(value, label: 'Kata sandi'),
                  onChanged: (_) => controller.errors.clearField('password'),
                  suffixIcon: IconButton(
                    onPressed: controller.togglePasswordVisibility,
                    tooltip: controller.obscurePassword.value
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              Obx(
                () => Padding(
                  padding: EdgeInsets.only(
                      top: controller.errors.message.value.isEmpty ? 0 : 16),
                  child:
                      FormErrorBanner(message: controller.errors.message.value),
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => PrimaryButton(
                  label: 'Masuk',
                  loadingLabel: 'Memeriksa akun',
                  isLoading: controller.isSubmitting.value,
                  onPressed: controller.submit,
                ),
              ),
            ],
          ),
        ),
      ),
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            'Belum punya akun?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkMuted,
                ),
          ),
          TextButton(
            onPressed: () => Get.toNamed(AppRoutes.register),
            child: const Text('Buat akun'),
          ),
        ],
      ),
    );
  }
}
