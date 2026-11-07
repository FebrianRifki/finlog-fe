import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  group('Formatters', () {
    test('formats currency and decimals with Indonesian grouping', () {
      expect(Formatters.currency(1500000), contains('1.500.000'));
      expect(Formatters.decimal(12500), '12.500');
      expect(Formatters.amountInput(9000), '9.000');
      expect(Formatters.amountInput(null), '');
    });

    test('derives month keys and periods from a date', () {
      final date = DateTime(2025, 3, 18);

      expect(Formatters.monthKey(date), '2025-03');
      expect(Formatters.period(date), '2025-03-01');
      expect(Formatters.isoDate(date), '2025-03-18');
      expect(Formatters.monthYear(date), 'Maret 2025');
    });

    test('parses formatted amount input', () {
      expect(Formatters.parseAmount('Rp 1.500.000'), 1500000);
      expect(Formatters.parseAmount(''), isNull);
    });

    test('moves between months without overflowing the year', () {
      expect(
          Formatters.addMonths(DateTime(2024, 12, 1), 1), DateTime(2025, 1, 1));
      expect(Formatters.addMonths(DateTime(2024, 1, 1), -1),
          DateTime(2023, 12, 1));
      expect(Formatters.firstDayOfMonth(DateTime(2025, 6, 20)),
          DateTime(2025, 6, 1));
    });
  });

  group('Payloads', () {
    test('creates transaction payload with allocation', () {
      const payload = CreateTransactionPayload(
        name: 'Belanja pasar',
        type: TransactionType.expense,
        amount: 85000,
        transactionDate: '2025-03-18',
        budgetAllocationId: 4,
      );

      expect(payload.toJson(), <String, dynamic>{
        'name': 'Belanja pasar',
        'type': 'expense',
        'amount': 85000,
        'transaction_date': '2025-03-18',
        'budget_allocation_id': 4,
      });
    });

    test('omits allocation for income payloads', () {
      const payload = CreateTransactionPayload(
        name: 'Gaji',
        type: TransactionType.income,
        amount: 9000000,
        transactionDate: '2025-03-01',
      );

      expect(payload.toJson().containsKey('budget_allocation_id'), isFalse);
    });

    test('creates allocation payload with snake_case keys', () {
      const payload = CreateBudgetAllocationPayload(
        monthlyBudgetId: 7,
        allocationItemId: 3,
        targetAmount: 1200000,
      );

      expect(payload.toJson(), <String, dynamic>{
        'monthly_budget_id': 7,
        'allocation_item_id': 3,
        'target_amount': 1200000,
      });
    });

    test('update payloads omit null fields', () {
      const payload = UpdateBudgetAllocationPayload(targetAmount: 500000);

      expect(payload.toJson(), <String, dynamic>{'target_amount': 500000});
    });
  });

  group('Filter params', () {
    test('serializes transaction filters', () {
      const filters = TransactionFilterParams(
        type: TransactionType.income,
        budgetAllocationId: 2,
        startDate: '2025-03-01',
        endDate: '2025-03-31',
        month: '2025-03',
      );

      expect(filters.toQuery(), <String, dynamic>{
        'type': 'income',
        'budget_allocation_id': 2,
        'start_date': '2025-03-01',
        'end_date': '2025-03-31',
        'month': '2025-03',
      });
    });

    test('omits empty transaction filters', () {
      const filters = TransactionFilterParams(
        startDate: '',
        endDate: '',
        month: '',
      );

      expect(filters.toQuery(), isEmpty);
    });

    test('serializes budget and allocation filters', () {
      expect(
        const MonthlyBudgetFilterParams(period: '2025-03-01', year: 2025)
            .toQuery(),
        <String, dynamic>{'period': '2025-03-01', 'year': 2025},
      );
      expect(
        const BudgetAllocationFilterParams(
          monthlyBudgetId: 1,
          allocationItemId: 9,
        ).toQuery(),
        <String, dynamic>{
          'monthly_budget_id': 1,
          'allocation_item_id': 9,
        },
      );
      expect(
        const AllocationItemFilterParams(categoryId: 5).toQuery(),
        <String, dynamic>{'category_id': 5},
      );
    });
  });
}
