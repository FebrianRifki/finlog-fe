import 'package:dio/dio.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'income is counted once after save, refresh and month changes, then removed on delete',
      () async {
    final dio = Dio();
    final transactions = <Map<String, dynamic>>[];
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      final data = switch ((request.method, request.path)) {
        ('GET', '/monthly-budgets') => [
            {
              'id': 1,
              'period': request.queryParameters['period'],
              'income_amount': 1000000
            }
          ],
        ('GET', '/budget-allocations') => [],
        ('POST', '/transactions') => () {
            final row = {'id': 1, ...request.data as Map<String, dynamic>};
            transactions.add(row);
            return row;
          }(),
        ('GET', '/transactions') => transactions
            .where((row) => row['transaction_date']
                .startsWith(request.queryParameters['month']))
            .toList(),
        ('DELETE', '/transactions/1') => transactions.removeAt(0),
        _ => fail('Unexpected request: ${request.method} ${request.path}'),
      };
      handler.resolve(Response(
        requestOptions: request,
        statusCode: 200,
        data: {'success': true, 'data': data},
      ));
    }));
    final api = ApiClient(dio);
    final dashboard = DashboardController(
      MonthlyBudgetApi(api),
      BudgetAllocationApi(api),
      TransactionApi(api),
      PeriodStore()..setMonth(DateTime(2026, 12)),
    );
    await dashboard.load();
    expect(dashboard.remaining, 1000000);
    await dashboard.addTransaction(const CreateTransactionPayload(
      name: 'Bonus',
      type: TransactionType.income,
      amount: 350000,
      transactionDate: '2026-12-19',
    ));
    expect(dashboard.remaining, 1350000);
    expect(dashboard.unallocated, 1000000);
    await dashboard.load();
    expect(dashboard.remaining, 1350000);
    await dashboard.nextMonth();
    expect(dashboard.remaining, 1000000);
    await dashboard.previousMonth();
    expect(dashboard.remaining, 1350000);
    await dashboard.deleteTransaction(1);
    expect(dashboard.remaining, 1000000);
    expect(dashboard.errorMessage.value, isEmpty);
  });
}
