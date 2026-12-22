import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/data/repositories/auth_api.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/main.dart';
import 'package:finlog_fe/modules/auth/login_view.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_view.dart';
import 'package:finlog_fe/modules/startup/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

class _Auth extends AuthStore {
  _Auth(ApiClient api) : super(AuthApi(api));

  final session = Completer<bool>();
  int calls = 0;

  @override
  Future<void> restoreSession() async {
    calls++;
    isAuthenticated.value = await session.future;
    isRestoring.value = false;
  }
}

class _Dashboard extends DashboardController {
  _Dashboard(ApiClient api)
      : super(MonthlyBudgetApi(api), BudgetAllocationApi(api),
            TransactionApi(api), PeriodStore());

  @override
  Future<void> load({bool showSpinner = true}) async {
    isLoading.value = false;
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('id'));
  tearDown(Get.reset);

  for (final signedIn in [false, true]) {
    final destination = signedIn ? DashboardView : LoginView;
    testWidgets('Splash is replaced by $destination after session restoration',
        (tester) async {
      Get.testMode = true;
      final api = ApiClient(Dio());
      final auth = _Auth(api);
      Get.put<AuthStore>(auth);
      if (signedIn) Get.put<DashboardController>(_Dashboard(api));

      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      await tester.runAsync(() => precacheImage(SplashScreen.logo, context));
      await tester.pumpWidget(FinLogStartup(auth: auth));
      expect(find.image(SplashScreen.logo), findsOneWidget);
      expect(find.text('FinLog'), findsOneWidget);
      expect(find.byType(FinLogApp), findsNothing);

      if (signedIn) {
        // A slow session check must not briefly expose the login form.
        await tester.pump(const Duration(seconds: 2));
        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.byType(LoginView), findsNothing);
        auth.session.complete(true);
      } else {
        auth.session.complete(false);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(SplashScreen), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 400));
      }

      await tester.pumpAndSettle();
      expect(find.byType(destination), findsOneWidget);
      expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
      expect(auth.calls, 1);
    });
  }
}
