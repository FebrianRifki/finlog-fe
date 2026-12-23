import 'package:dio/dio.dart';
import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/data/models/allocation_item_model.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/category_model.dart';
import 'package:finlog_fe/data/models/monthly_budget_model.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/data/models/user_model.dart';
import 'package:finlog_fe/data/repositories/allocation_item_api.dart';
import 'package:finlog_fe/data/repositories/auth_api.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/category_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/modules/auth/login_controller.dart';
import 'package:finlog_fe/modules/auth/login_view.dart';
import 'package:finlog_fe/modules/auth/register_controller.dart';
import 'package:finlog_fe/modules/auth/register_view.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_view.dart';
import 'package:finlog_fe/modules/plan/plan_controller.dart';
import 'package:finlog_fe/modules/plan/plan_view.dart';
import 'package:finlog_fe/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

class DemoDashboard extends DashboardController {
  DemoDashboard(ApiClient api, PeriodStore period)
      : super(MonthlyBudgetApi(api), BudgetAllocationApi(api),
            TransactionApi(api), period);
  @override
  Future<void> load({bool showSpinner = true}) async {
    isLoading.value = false;
  }
}

class DemoPlan extends PlanController {
  DemoPlan(ApiClient api, PeriodStore period)
      : super(CategoryApi(api), AllocationItemApi(api), MonthlyBudgetApi(api),
            BudgetAllocationApi(api), TransactionApi(api), period);
  @override
  Future<void> load({bool showSpinner = true}) async {
    isLoading.value = false;
  }
}

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(320, 640),
    const Size(1280, 840)
  ]) {
    testWidgets('Auth, monthly balance, transaction form and plan at $size',
        (tester) async {
      Get.testMode = true;
      addTearDown(Get.reset);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await initializeDateFormatting('id');
      final api = ApiClient(Dio());
      final auth = Get.put(AuthStore(AuthApi(api)));
      auth.user.value =
          const UserModel(id: 1, name: 'Dinda', email: 'dinda@example.com');
      Get.put(LoginController(auth));
      Get.put(RegisterController(auth));
      final period = PeriodStore()..setMonth(DateTime(2026, 12));
      final dashboard =
          Get.put<DashboardController>(DemoDashboard(api, period));
      final plan = Get.put<PlanController>(DemoPlan(api, period));
      Future<void> showPage(Widget page) async {
        await tester.pumpWidget(GetMaterialApp(
          theme: AppTheme.light,
          home: page,
          getPages: [
            GetPage(name: AppRoutes.plan, page: () => const PlanView())
          ],
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await showPage(const LoginView());
      await tester.tap(find.byTooltip('Tampilkan kata sandi'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sembunyikan kata sandi'), findsOneWidget);
      await showPage(const RegisterView());
      expect(find.text('Ulangi kata sandi'), findsOneWidget);
      await showPage(const DashboardView());
      expect(find.text('Buat rencana'), findsOneWidget);
      const bonus = TransactionModel(
        id: 3,
        userId: 1,
        name: 'Bonus',
        type: TransactionType.income,
        amount: 350000,
        transactionDate: '2026-12-19',
      );
      dashboard.transactions.add(bonus);
      dashboard.update();
      await tester.pumpAndSettle();
      expect(find.text('Saldo tersedia'), findsOneWidget);
      expect(find.text('Rp 350.000'), findsWidgets);
      dashboard.transactions.clear();
      dashboard.budget.value = const MonthlyBudgetModel(
          id: 1, userId: 1, period: '2026-12-01', incomeAmount: 7500000);
      for (final (id, label, amount, spent) in [
        (1, 'Makan & minum', 2500000, 1275000),
        (2, 'Transportasi', 800000, 700000)
      ]) {
        final item = AllocationItemModel(id: id, categoryId: 1, name: label);
        final allocation = BudgetAllocationModel(
            id: id,
            monthlyBudgetId: 1,
            allocationItemId: id,
            targetAmount: amount,
            allocationItem: item);
        dashboard.allocations.add(allocation);
        plan.items.add(item);
        dashboard.transactions.add(TransactionModel(
            id: id,
            userId: 1,
            name: id == 1 ? 'Belanja bulanan' : 'Bensin',
            type: TransactionType.expense,
            amount: spent,
            transactionDate: '2026-12-18',
            budgetAllocationId: id,
            budgetAllocation: allocation));
      }
      dashboard.update();
      await tester.pumpAndSettle();
      expect(find.text('Rp 5.525.000'), findsWidgets);
      expect(find.text('Buat rencana'), findsNothing);
      dashboard.transactions.add(bonus);
      dashboard.update();
      await tester.pumpAndSettle();
      expect(find.text('Rp 5.875.000'), findsWidgets);
      expect(find.text('Rp 7.850.000'), findsWidgets);
      expect(find.text('25% dari pemasukan terpakai'), findsOneWidget);
      await tester.tap(find.byTooltip('Atur pemasukan'));
      await tester.pumpAndSettle();
      expect(find.text('7.500.000'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catat transaksi'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan transaksi'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      plan.budget.value = dashboard.budget.value;
      plan.allocations.assignAll(dashboard.allocations);
      plan.transactions.assignAll(dashboard.transactions);
      plan.categories.add(
          const CategoryModel(id: 1, userId: 1, name: 'Kebutuhan sehari-hari'));
      await tester.tap(find.text('Rencana'));
      await tester.pumpAndSettle();
      expect(find.text('Rp 4.200.000'), findsWidgets);
      expect(find.text('Rp 5.875.000'), findsOneWidget);
      expect(find.text('Anggaran bulanan'), findsOneWidget);
      plan.budget.value = const MonthlyBudgetModel(
          id: 1, userId: 1, period: '2026-12-01', incomeAmount: 4000000);
      plan.allocations.clear();
      plan.transactions.assignAll(const [
        TransactionModel(
            id: 4,
            userId: 1,
            name: 'Belanja',
            type: TransactionType.expense,
            amount: 471750,
            transactionDate: '2026-12-19'),
      ]);
      plan.update();
      await tester.pumpAndSettle();
      expect(find.text('Belum ada anggaran'), findsOneWidget);
      expect(find.text('Rp 4.000.000'), findsNWidgets(2));
      expect(find.text('Rp 3.528.250'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Catat transaksi'), findsOneWidget);
    });
  }
}
