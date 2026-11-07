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
      description: 'Lanjutkan catatan pemasukan dan pengeluaran bulan ini.',
      form: AutofillGroup(
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Obx(
                () => AppTextField(
                  label: 'Email',
                  hint: 'nama@contoh.com',
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.email],
                  errorText: controller.errors['email'],
                  validator: FormValidators.email,
                  onChanged: (_) => controller.errors.clearField('email'),
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => AppTextField(
                  label: 'Kata sandi',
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
                  padding: const EdgeInsets.only(top: 16),
                  child:
                      FormErrorBanner(message: controller.errors.message.value),
                ),
              ),
              const SizedBox(height: 20),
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
