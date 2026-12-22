import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/forms/form_validators.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/modules/auth/register_controller.dart';
import 'package:finlog_fe/modules/auth/widgets/auth_scaffold.dart';
import 'package:finlog_fe/routes/app_routes.dart';
import 'package:finlog_fe/shared/widgets/app_text_field.dart';
import 'package:finlog_fe/shared/widgets/form_error_banner.dart';
import 'package:finlog_fe/shared/widgets/primary_button.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Buat akun FinLog',
      description: 'Mulai rencanakan pengeluaran bulananmu.',
      compact: true,
      form: AutofillGroup(
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Obx(
                () => AppTextField(
                  label: 'Nama',
                  leading: Icons.person_outline_rounded,
                  hint: 'Nama yang ingin dipakai',
                  controller: controller.nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.name],
                  errorText: controller.errors['name'],
                  validator: FormValidators.name,
                  onChanged: (_) => controller.errors.clearField('name'),
                ),
              ),
              const SizedBox(height: 18),
              Obx(
                () => AppTextField(
                  label: 'Email',
                  leading: Icons.mail_outline_rounded,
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
              const SizedBox(height: 18),
              Obx(
                () => AppTextField(
                  label: 'Kata sandi',
                  leading: Icons.lock_outline_rounded,
                  hint: 'Minimal 8 karakter',
                  controller: controller.passwordController,
                  obscureText: controller.obscurePassword.value,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  errorText: controller.errors['password'],
                  validator: FormValidators.password,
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
              const SizedBox(height: 18),
              Obx(
                () => AppTextField(
                  label: 'Ulangi kata sandi',
                  leading: Icons.lock_outline_rounded,
                  hint: 'Masukkan ulang kata sandi',
                  controller: controller.confirmationController,
                  obscureText: controller.obscureConfirmation.value,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  errorText: controller.errors['password_confirmation'],
                  validator: (value) => FormValidators.passwordConfirmation(
                    value,
                    controller.passwordController.text,
                  ),
                  onChanged: (_) =>
                      controller.errors.clearField('password_confirmation'),
                  suffixIcon: IconButton(
                    onPressed: controller.toggleConfirmationVisibility,
                    tooltip: controller.obscureConfirmation.value
                        ? 'Tampilkan ulangi kata sandi'
                        : 'Sembunyikan ulangi kata sandi',
                    icon: Icon(
                      controller.obscureConfirmation.value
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
                  label: 'Buat akun',
                  loadingLabel: 'Menyiapkan akun',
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
            'Sudah punya akun?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkMuted,
                ),
          ),
          TextButton(
            onPressed: () => Get.offNamed(AppRoutes.login),
            child: const Text('Masuk'),
          ),
        ],
      ),
    );
  }
}
