import 'transaction_model.dart';

class CreateCategoryPayload {
  const CreateCategoryPayload({required this.name});

  final String name;

  Map<String, dynamic> toJson() => <String, dynamic>{'name': name};
}

class UpdateCategoryPayload {
  const UpdateCategoryPayload({required this.name});

  final String name;

  Map<String, dynamic> toJson() => <String, dynamic>{'name': name};
}

class CreateAllocationItemPayload {
  const CreateAllocationItemPayload({
    required this.categoryId,
    required this.name,
  });

  final int categoryId;
  final String name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'category_id': categoryId,
      'name': name,
    };
  }
}

class UpdateAllocationItemPayload {
  const UpdateAllocationItemPayload({
    this.categoryId,
    this.name,
  });

  final int? categoryId;
  final String? name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
    };
  }
}

class CreateMonthlyBudgetPayload {
  const CreateMonthlyBudgetPayload({
    required this.period,
    required this.incomeAmount,
  });

  final String period;
  final int incomeAmount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'period': period,
      'income_amount': incomeAmount,
    };
  }
}

class UpdateMonthlyBudgetPayload {
  const UpdateMonthlyBudgetPayload({
    this.period,
    this.incomeAmount,
  });

  final String? period;
  final int? incomeAmount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (period != null) 'period': period,
      if (incomeAmount != null) 'income_amount': incomeAmount,
    };
  }
}

class CreateBudgetAllocationPayload {
  const CreateBudgetAllocationPayload({
    required this.monthlyBudgetId,
    required this.allocationItemId,
    required this.targetAmount,
  });

  final int monthlyBudgetId;
  final int allocationItemId;
  final int targetAmount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'monthly_budget_id': monthlyBudgetId,
      'allocation_item_id': allocationItemId,
      'target_amount': targetAmount,
    };
  }
}

class UpdateBudgetAllocationPayload {
  const UpdateBudgetAllocationPayload({
    this.monthlyBudgetId,
    this.allocationItemId,
    this.targetAmount,
  });

  final int? monthlyBudgetId;
  final int? allocationItemId;
  final int? targetAmount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (monthlyBudgetId != null) 'monthly_budget_id': monthlyBudgetId,
      if (allocationItemId != null) 'allocation_item_id': allocationItemId,
      if (targetAmount != null) 'target_amount': targetAmount,
    };
  }
}

class CreateTransactionPayload {
  const CreateTransactionPayload({
    required this.name,
    required this.type,
    required this.amount,
    required this.transactionDate,
    this.description,
    this.items,
    this.budgetAllocationId,
  });

  final String name;
  final TransactionType type;
  final int amount;
  final String transactionDate;
  final String? description;
  final List<TransactionItem>? items;
  final int? budgetAllocationId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'type': type.apiValue,
      'amount': amount,
      'transaction_date': transactionDate,
      if (description != null) 'description': description,
      if (items != null) 'items': items!.map((item) => item.toJson()).toList(),
      if (budgetAllocationId != null)
        'budget_allocation_id': budgetAllocationId,
    };
  }
}

class UpdateTransactionPayload {
  const UpdateTransactionPayload({
    this.name,
    this.type,
    this.amount,
    this.transactionDate,
    this.description,
    this.items,
    this.budgetAllocationId,
  });

  final String? name;
  final TransactionType? type;
  final int? amount;
  final String? transactionDate;
  final String? description;
  final List<TransactionItem>? items;
  final int? budgetAllocationId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (name != null) 'name': name,
      if (type != null) 'type': type!.apiValue,
      if (amount != null) 'amount': amount,
      if (transactionDate != null) 'transaction_date': transactionDate,
      if (description != null) 'description': description,
      if (items != null) 'items': items!.map((item) => item.toJson()).toList(),
      if (budgetAllocationId != null)
        'budget_allocation_id': budgetAllocationId,
    };
  }
}
