import 'transaction_model.dart';

class MonthlyBudgetFilterParams {
  const MonthlyBudgetFilterParams({
    this.period,
    this.year,
  });

  final String? period;
  final int? year;

  Map<String, dynamic> toQuery() {
    return <String, dynamic>{
      if (period != null && period!.isNotEmpty) 'period': period,
      if (year != null) 'year': year,
    };
  }
}

class BudgetAllocationFilterParams {
  const BudgetAllocationFilterParams({
    this.monthlyBudgetId,
    this.allocationItemId,
  });

  final int? monthlyBudgetId;
  final int? allocationItemId;

  Map<String, dynamic> toQuery() {
    return <String, dynamic>{
      if (monthlyBudgetId != null) 'monthly_budget_id': monthlyBudgetId,
      if (allocationItemId != null) 'allocation_item_id': allocationItemId,
    };
  }
}

class AllocationItemFilterParams {
  const AllocationItemFilterParams({this.categoryId});

  final int? categoryId;

  Map<String, dynamic> toQuery() {
    return <String, dynamic>{
      if (categoryId != null) 'category_id': categoryId,
    };
  }
}

class TransactionFilterParams {
  const TransactionFilterParams({
    this.type,
    this.budgetAllocationId,
    this.startDate,
    this.endDate,
    this.month,
  });

  final TransactionType? type;
  final int? budgetAllocationId;
  final String? startDate;
  final String? endDate;
  final String? month;

  Map<String, dynamic> toQuery() {
    return <String, dynamic>{
      if (type != null) 'type': type!.apiValue,
      if (budgetAllocationId != null)
        'budget_allocation_id': budgetAllocationId,
      if (startDate != null && startDate!.isNotEmpty) 'start_date': startDate,
      if (endDate != null && endDate!.isNotEmpty) 'end_date': endDate,
      if (month != null && month!.isNotEmpty) 'month': month,
    };
  }
}
