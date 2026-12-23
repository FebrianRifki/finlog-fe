import 'package:finlog_fe/data/models/savings.dart';
import 'package:finlog_fe/data/repositories/savings_api.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/allocation_item_model.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/category_model.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/monthly_budget_model.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/data/repositories/allocation_item_api.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/category_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';

class PlanController extends GetxController {
  PlanController(
    this._categories,
    this._items,
    this._budgets,
    this._allocations,
    this._transactions,
    this._period,
  );

  final CategoryApi _categories;
  final AllocationItemApi _items;
  final MonthlyBudgetApi _budgets;
  final BudgetAllocationApi _allocations;
  final TransactionApi _transactions;
  final PeriodStore _period;

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<AllocationItemModel> items = <AllocationItemModel>[].obs;
  final RxList<BudgetAllocationModel> allocations =
      <BudgetAllocationModel>[].obs;
  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  final Rxn<MonthlyBudgetModel> budget = Rxn<MonthlyBudgetModel>();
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

  int get additionalIncome => transactions
      .where((transaction) => transaction.isIncome)
      .fold<int>(0, (sum, transaction) => sum + transaction.amount);

  int get remaining =>
      summary?.available ?? income + additionalIncome - totalExpense;

  int get totalExpense {
    return transactions
        .where((transaction) => transaction.isExpense)
        .fold<int>(0, (sum, transaction) => sum + transaction.amount);
  }

  List<AllocationItemModel> itemsForCategory(int categoryId) {
    return items
        .where((item) => item.categoryId == categoryId)
        .toList(growable: false);
  }

  List<AllocationItemModel> get availableItemsForAllocation {
    if (budget.value == null) return const <AllocationItemModel>[];
    final Set<int> allocatedItemIds =
        allocations.map((allocation) => allocation.allocationItemId).toSet();
    allocatedItemIds.addAll(summary?.convertedItems ?? const <int>{});
    return items
        .where((item) => !allocatedItemIds.contains(item.id))
        .toList(growable: false);
  }

  BudgetAllocationModel? allocationForItem(int itemId) {
    for (final BudgetAllocationModel allocation in allocations) {
      if (allocation.allocationItemId == itemId) return allocation;
    }
    return null;
  }

  int spentForAllocation(BudgetAllocationModel allocation) {
    return transactions
        .where(
          (transaction) =>
              transaction.isExpense &&
              transaction.budgetAllocationId == allocation.id,
        )
        .fold<int>(0, (sum, transaction) => sum + transaction.amount);
  }

  double ratioForAllocation(BudgetAllocationModel allocation) {
    if (allocation.targetAmount <= 0) {
      return spentForAllocation(allocation) > 0 ? 1.1 : 0;
    }
    return spentForAllocation(allocation) / allocation.targetAmount;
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
        <Future<dynamic>>[
          _categories.list(),
          _items.list(),
          _transactions.list(
            filters: TransactionFilterParams(month: _period.monthKey),
          ),
          allocationsFuture,
          summaryFuture,
        ],
        eagerError: true,
      );
      if (request != _requestId) return;

      categories.assignAll(loaded[0] as List<CategoryModel>);
      items.assignAll(loaded[1] as List<AllocationItemModel>);
      summary = loaded.last as FinancialSummary?;
      transactions.assignAll(loaded[2] as List<TransactionModel>);
      allocations.assignAll(loaded[3] as List<BudgetAllocationModel>);
    } on ApiException catch (error) {
      if (request == _requestId) {
        errorMessage.value = error.displayMessage;
      }
    } catch (_) {
      if (request == _requestId) {
        errorMessage.value = 'Anggaran gagal dimuat. Coba lagi.';
      }
    } finally {
      if (request == _requestId) {
        isLoading.value = false;
        if (!isClosed) update();
      }
    }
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

  Future<void> createCategory(String name) async {
    await _categories.create(CreateCategoryPayload(name: name));
    await load(showSpinner: false);
  }

  Future<void> updateCategory(int id, String name) async {
    await _categories.update(id, UpdateCategoryPayload(name: name));
    await load(showSpinner: false);
  }

  Future<void> deleteCategory(int id) async {
    await _categories.delete(id);
    await load(showSpinner: false);
  }

  Future<void> createItem(int categoryId, String name) async {
    await _items.create(
      CreateAllocationItemPayload(categoryId: categoryId, name: name),
    );
    await load(showSpinner: false);
  }

  Future<void> updateItem(int id, int categoryId, String name) async {
    await _items.update(
      id,
      UpdateAllocationItemPayload(categoryId: categoryId, name: name),
    );
    await load(showSpinner: false);
  }

  Future<void> deleteItem(int id) async {
    await _items.delete(id);
    await load(showSpinner: false);
  }

  Future<void> createAllocation(int itemId, int targetAmount) async {
    final MonthlyBudgetModel? current = budget.value;
    if (current == null) {
      throw ApiException(
        message: 'Buat pemasukan bulan ini sebelum menambah anggaran.',
      );
    }

    await _allocations.create(
      CreateBudgetAllocationPayload(
        monthlyBudgetId: current.id,
        allocationItemId: itemId,
        targetAmount: targetAmount,
      ),
    );
    await load(showSpinner: false);
  }

  Future<void> updateAllocation(int id, int targetAmount) async {
    await _allocations.update(
      id,
      UpdateBudgetAllocationPayload(targetAmount: targetAmount),
    );
    await load(showSpinner: false);
  }

  Future<void> deleteAllocation(int id) async {
    await _allocations.delete(id);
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
