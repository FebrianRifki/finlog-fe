import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/monthly_budget_model.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transaction_row.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transactions_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

class _Transactions extends Fake implements TransactionApi {
  final rows = [
    for (int id = 1; id <= 12; id++)
      TransactionModel(
        id: id,
        userId: 1,
        name: 'Catatan $id',
        type: TransactionType.expense,
        amount: 10000,
        transactionDate: id == 12 ? '2025-12-31' : '2026-01-02',
      ),
  ];
  bool offline = false;
  int historyRequests = 0;

  @override
  Future<List<TransactionModel>> list(
      {TransactionFilterParams? filters}) async {
    final month = filters?.month;
    if (month == null) historyRequests++;
    if (offline) throw ApiException(message: 'Koneksi terputus');
    return rows
        .where((row) => month == null || row.transactionDate.startsWith(month))
        .toList();
  }

  @override
  Future<String> delete(int id) async {
    rows.removeWhere((row) => row.id == id);
    return 'OK';
  }
}

class _Budgets extends Fake implements MonthlyBudgetApi {
  @override
  Future<List<MonthlyBudgetModel>> list(
          {MonthlyBudgetFilterParams? filters}) async =>
      [];
}

class _Allocations extends Fake implements BudgetAllocationApi {}

void main() {
  setUpAll(() => initializeDateFormatting('id'));
  late _Transactions api;
  late DashboardController dashboard;
  setUp(() {
    api = _Transactions();
    final period = PeriodStore()..setMonth(DateTime(2026, 1));
    dashboard =
        Get.put(DashboardController(_Budgets(), _Allocations(), api, period));
  });
  tearDown(Get.reset);

  Future<void> pumpSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: GetBuilder<DashboardController>(
            builder: (controller) => TransactionsSection(
              controller: controller,
              onAdd: () {},
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('preview shows five, history covers all months independently',
      (tester) async {
    await pumpSection(tester);
    expect(api.historyRequests, 0);
    expect(find.text('5 dari 11 transaksi'), findsOneWidget);
    expect(
        tester
            .widgetList<TransactionRow>(find.byType(TransactionRow))
            .map((row) => row.transaction.id),
        [11, 10, 9, 8, 7]);
    expect(dashboard.totalExpense, 110000);

    await tester.tap(find.text('Tampilkan semua'));
    await tester.pumpAndSettle();
    expect(api.historyRequests, 1);
    expect(find.text('12 transaksi'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Catatan 12'), 300,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('Catatan 12'), findsOneWidget);

    await tester.tap(find.text('Semua bulan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desember 2025').last);
    await tester.pumpAndSettle();
    expect(find.text('1 transaksi'), findsOneWidget);
    expect(find.text('Catatan 12'), findsOneWidget);
    expect(find.text('Catatan 11'), findsNothing);
    await tester.tap(find.text('Desember 2025'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua bulan').last);
    await tester.pumpAndSettle();
    expect(find.text('12 transaksi'), findsOneWidget);
    expect(api.historyRequests, 1);
    expect(dashboard.month, DateTime(2026, 1));
    expect(dashboard.totalExpense, 110000);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(TransactionRow), findsNWidgets(5));
  });

  testWidgets(
      'deleting a history row refreshes the dashboard and fills the preview',
      (tester) async {
    await pumpSection(tester);
    await tester.tap(find.text('Tampilkan semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Aksi transaksi').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus transaksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('11 transaksi'), findsOneWidget);
    expect(find.text('Catatan 11'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('5 dari 10 transaksi'), findsOneWidget);
    expect(find.text('Catatan 6'), findsOneWidget);
    expect(dashboard.totalExpense, 100000);
  });

  testWidgets('empty month still opens history with retry and empty states',
      (tester) async {
    await pumpSection(tester);
    await dashboard.nextMonth();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada transaksi bulan ini'), findsOneWidget);
    api.offline = true;
    await tester.tap(find.text('Tampilkan semua'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat gagal dimuat'), findsOneWidget);
    api.offline = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('12 transaksi'), findsOneWidget);
    api.rows.clear();
    await tester.tap(find.byTooltip('Muat ulang riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada transaksi'), findsOneWidget);
  });
}
