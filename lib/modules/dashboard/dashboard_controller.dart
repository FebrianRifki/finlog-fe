import 'package:finlog_fe/data/models/savings.dart';
import 'package:finlog_fe/data/repositories/savings_api.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/monthly_budget_model.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';

class DashboardController extends GetxController {
  DashboardController(
    this._budgets,
    this._allocations,
    this._transactions,
    this._period,
  );

  final MonthlyBudgetApi _budgets;
  final BudgetAllocationApi _allocations;
  final TransactionApi _transactions;
  final PeriodStore _period;

  final Rxn<MonthlyBudgetModel> budget = Rxn<MonthlyBudgetModel>();
  final RxList<BudgetAllocationModel> allocations =
      <BudgetAllocationModel>[].obs;
  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  FinancialSummary? summary;
  int _requestId = 0;

  DateTime get month => _period.month;
  String get monthLabel => Formatters.monthYear(month);
  bool get hasBudget => budget.value != null;

  int get income => budget.value?.incomeAmount ?? 0;

  int get totalAllocated {
    return allocations.fold<int>(
      0,
      (sum, allocation) => sum + allocation.targetAmount,
    );
  }

  int get unallocated => income - totalAllocated;

  int get totalExpense {
    return transactions
        .where((transaction) => transaction.isExpense)
        .fold<int>(0, (sum, transaction) => sum + transaction.amount);
  }

  int get totalRecordedIncome {
    return transactions
        .where((transaction) => transaction.isIncome)
        .fold<int>(0, (sum, transaction) => sum + transaction.amount);
  }

  // Keep the editable budget separate from income added through transactions.
  int get totalIncome => income + totalRecordedIncome;

  int get remaining => summary?.available ?? totalIncome - totalExpense;

  int get transactionCount => transactions.length;

  int get allocationCount => allocations.length;

  int get categoryCount {
    return allocations
        .map((allocation) => allocation.categoryName)
        .where((name) => name.isNotEmpty)
        .toSet()
        .length;
  }

  double get expenseRatio {
    final available = totalIncome;
    if (available <= 0) {
      return totalExpense > 0 ? 1.1 : 0;
    }
    return totalExpense / available;
  }

  static const int recentTransactionLimit = 5;

  List<TransactionModel> get recentTransactions =>
      _newestFirst(transactions).take(recentTransactionLimit).toList();

  // Full history must not replace the selected month's balance data.
  Future<List<TransactionModel>> fetchTransactionHistory() async =>
      _newestFirst(await _transactions.list());

  static List<TransactionModel> _newestFirst(List<TransactionModel> rows) {
    final sorted = List<TransactionModel>.of(rows);
    sorted.sort((a, b) {
      final int byDate = b.date.compareTo(a.date);
      if (byDate != 0) return byDate;
      return b.id.compareTo(a.id);
    });
    return sorted;
  }

  int spentForAllocation(int allocationId) {
    return transactions
        .where(
          (transaction) =>
              transaction.isExpense &&
              transaction.budgetAllocationId == allocationId,
        )
        .fold<int>(0, (sum, transaction) => sum + transaction.amount);
  }

  int remainingForAllocation(BudgetAllocationModel allocation) {
    return allocation.targetAmount - spentForAllocation(allocation.id);
  }

  double ratioForAllocation(BudgetAllocationModel allocation) {
    if (allocation.targetAmount <= 0) {
      return spentForAllocation(allocation.id) > 0 ? 1.1 : 0;
    }
    return spentForAllocation(allocation.id) / allocation.targetAmount;
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool showSpinner = true}) async {
    final int request = ++_requestId;

    if (showSpinner) {
      isLoading.value = true;
    }
    errorMessage.value = '';
    update();

    try {
      final List<MonthlyBudgetModel> budgets = await _budgets.list(
        filters: MonthlyBudgetFilterParams(period: _period.period),
      );
      if (request != _requestId) return;

      budget.value = budgets.isEmpty ? null : budgets.first;

      final Future<List<TransactionModel>> transactionsFuture =
          _transactions.list(
        filters: TransactionFilterParams(month: _period.monthKey),
      );
      final Future<List<BudgetAllocationModel>> allocationsFuture =
          budget.value == null
              ? Future<List<BudgetAllocationModel>>.value(
                  const <BudgetAllocationModel>[],
                )
              : _allocations.list(
                  filters: BudgetAllocationFilterParams(
                    monthlyBudgetId: budget.value!.id,
                  ),
                );

      final summaryFuture = Get.isRegistered<SavingsApi>()
          ? Get.find<SavingsApi>().summary(_period.monthKey)
          : Future<FinancialSummary?>.value();
      final List<dynamic> loaded = await Future.wait<dynamic>(
        <Future<dynamic>>[transactionsFuture, allocationsFuture, summaryFuture],
        eagerError: true,
      );
      if (request != _requestId) return;

      summary = loaded.last as FinancialSummary?;
      transactions.assignAll(loaded[0] as List<TransactionModel>);
      allocations.assignAll(loaded[1] as List<BudgetAllocationModel>);
    } on ApiException catch (error) {
      if (request == _requestId) {
        errorMessage.value = error.displayMessage;
      }
    } catch (_) {
      if (request == _requestId) {
        errorMessage.value = 'Ringkasan gagal dimuat. Coba lagi.';
      }
    } finally {
      if (request == _requestId) {
        isLoading.value = false;
        if (!isClosed) update();
      }
    }
  }

  Future<void> refreshAfterPlan(DateTime previousMonth) async {
    final changed = month != previousMonth;
    if (changed) _resetMonth();
    await load(showSpinner: changed);
  }

  Future<void> previousMonth() async {
    _period.previous();
    _resetMonth();
    await load();
  }

  Future<void> nextMonth() async {
    _period.next();
    _resetMonth();
    await load();
  }

  Future<void> saveBudget(int incomeAmount) async {
    final MonthlyBudgetModel? current = budget.value;
    if (current == null) {
      await _budgets.create(
        CreateMonthlyBudgetPayload(
          period: _period.period,
          incomeAmount: incomeAmount,
        ),
      );
    } else {
      await _budgets.update(
        current.id,
        UpdateMonthlyBudgetPayload(incomeAmount: incomeAmount),
      );
    }

    await load(showSpinner: false);
  }

  Future<void> addTransaction(CreateTransactionPayload payload) async {
    await _transactions.create(payload);
    await load(showSpinner: false);
  }

  Future<void> updateDetails(int id, CreateTransactionPayload values) async {
    await _transactions.update(
        id,
        UpdateTransactionPayload(
          name: values.name,
          amount: values.amount,
          description: values.description ?? '',
          items: values.items ?? const [],
        ));
    await load(showSpinner: false);
  }

  Future<void> deleteTransaction(int id) async {
    await _transactions.delete(id);
    await load(showSpinner: false);
  }

  void _resetMonth() {
    summary = null;
    budget.value = null;
    allocations.clear();
    transactions.clear();
    errorMessage.value = '';
  }
}
