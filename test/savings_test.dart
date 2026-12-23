import 'package:dio/dio.dart';
import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/data/repositories/allocation_item_api.dart';
import 'package:finlog_fe/data/repositories/auth_api.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/category_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/savings_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/date_symbol_data_local.dart';

void main() {
  testWidgets('Convert a monthly target, retry a deposit and refresh all tabs',
      (tester) async {
    Get.testMode = true;
    addTearDown(Get.reset);
    await initializeDateFormatting('id');
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    var converted = false;
    var balance = 0;
    final keys = <String>[];
    const item = {'id': 2, 'name': 'Nikah', 'category_id': 1};
    dio.interceptors.add(InterceptorsWrapper(onRequest: (r, h) {
      if (r.path == '/budget-allocations/8/convert-to-saving') {
        expect(r.data['target_amount'], 20000000);
        converted = true;
      }
      if (r.path == '/saving-goals/9/deposit') {
        keys.add(r.data['idempotency_key']);
        if (keys.length == 1) {
          h.reject(DioException(
              requestOptions: r, type: DioExceptionType.connectionError));
          return;
        }
        balance = r.data['amount'];
      }
      final goal = {
        'id': 9,
        'name': 'Nikah',
        'balance': balance,
        'target_amount': 20000000
      };
      final data = switch (r.path) {
        '/monthly-budgets' => [
            {'id': 3, 'income_amount': 4000000, 'period': '2026-12-01'}
          ],
        '/budget-allocations' => [
            if (!converted)
              {
                'id': 8,
                'monthly_budget_id': 3,
                'allocation_item_id': 2,
                'target_amount': 20000000,
                'allocation_item': item
              }
          ],
        '/allocation-items' => [item],
        '/categories' => [
            {'id': 1, 'name': 'Saving'}
          ],
        '/financial-summary' => {
            'available_balance': 4000000 - balance,
            'total_assets': 4000000,
            'total_savings': balance,
            'converted_item_ids': [if (converted) 2],
            'saving_deposits': balance
          },
        '/saving-goals' => [if (converted) goal],
        '/saving-transactions' => [
            if (balance > 0)
              {
                'id': 13,
                'amount': balance,
                'type': 'deposit',
                'goal_name': 'Nikah',
                'transaction_date': '2026-12-21'
              }
          ],
        '/transactions' => [],
        '/budget-allocations/8/convert-to-saving' ||
        '/saving-goals/9/deposit' =>
          goal,
        _ => fail(r.path)
      };
      h.resolve(
          Response(requestOptions: r, statusCode: 200, data: {'data': data}));
    }));
    final api = ApiClient(dio);
    Get.put(AuthStore(AuthApi(api)));
    Get.put(SavingsApi(api));
    Get.put(CategoryApi(api));
    Get.put(AllocationItemApi(api));
    final period = Get.put(PeriodStore()..setMonth(DateTime(2026, 12)));
    Get.put(DashboardController(
        Get.put(MonthlyBudgetApi(api)),
        Get.put(BudgetAllocationApi(api)),
        Get.put(TransactionApi(api)),
        period));
    await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.light, home: const HomeShell()));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Anggaran'));
    await tap(find.byTooltip('Aksi anggaran'));
    await tap(find.text('Pindahkan ke Tabungan'));
    expect(find.text('Tabungan baru dimulai dari Rp 0.'), findsOneWidget);
    await tap(find.text('Pindahkan'));
    expect(converted, isTrue);
    await tap(find.text('Tabungan'));
    await tap(find.text('Setor'));
    await tester.enterText(find.byType(TextFormField).first, '500000');
    await tap(find.text('Setor').last);
    await tap(find.text('Setor').last);
    expect(keys.length, 2);
    expect(keys.first, keys.last);
    expect(balance, 500000);
    await tap(find.text('Transaksi'));
    expect(find.text('Nikah'), findsOneWidget);
    await tap(find.text('Anggaran'));
    expect(find.text('Belum ada anggaran'), findsOneWidget);
    expect(find.text('Tambah anggaran'), findsNothing);
    await tap(find.text('Beranda'));
    expect(find.text('Rp 3.500.000'), findsWidgets);
  });
}
