import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/repositories/auth_api.dart';
import 'package:finlog_fe/modules/auth/login_controller.dart';
import 'package:finlog_fe/modules/auth/login_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('login view renders the FinLog sign in form', (tester) async {
    Get.testMode = true;

    final auth = AuthStore(AuthApi(ApiClient(Dio())));
    Get.put<LoginController>(LoginController(auth));

    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));
    await tester.pump();

    expect(find.text('Masuk ke FinLog'), findsOneWidget);
    expect(find.text('Username atau Email'), findsOneWidget);
    expect(find.text('Kata sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    final form = Get.find<LoginController>().formKey.currentState!;
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.last, 'password123');
    for (final login in ['Jane Doe', 'jane@example.com']) {
      await tester.enterText(fields.first, login);
      expect(form.validate(), isTrue);
    }
    await tester.enterText(fields.first, '  ');
    expect(form.validate(), isFalse);

    Get.reset();
  });
}
