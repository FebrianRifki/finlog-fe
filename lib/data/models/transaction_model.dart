import 'budget_allocation_model.dart';
import 'json_utils.dart';

enum TransactionType { expense, income }

extension TransactionTypeApi on TransactionType {
  String get apiValue => this == TransactionType.expense ? 'expense' : 'income';
}

TransactionType transactionTypeFromApi(String? value) {
  return value == 'income' ? TransactionType.income : TransactionType.expense;
}

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.amount,
    required this.transactionDate,
    this.budgetAllocationId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.budgetAllocation,
  });

  final int id;
  final int userId;
  final int? budgetAllocationId;
  final String name;
  final TransactionType type;
  final int amount;
  final String transactionDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final BudgetAllocationModel? budgetAllocation;

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;

  DateTime get date {
    return DateTime.tryParse(transactionDate) ?? DateTime.now();
  }

  String get allocationName => budgetAllocation?.itemName ?? '';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final allocationJson = parseMap(json['budget_allocation']);
    return TransactionModel(
      id: parseInt(json['id']),
      userId: parseInt(json['user_id']),
      budgetAllocationId: parseNullableInt(json['budget_allocation_id']),
      name: parseString(json['name']),
      type: transactionTypeFromApi(json['type']?.toString()),
      amount: parseInt(json['amount']),
      transactionDate: parseString(json['transaction_date']),
      createdAt: parseNullableDate(json['created_at']),
      updatedAt: parseNullableDate(json['updated_at']),
      deletedAt: parseNullableDate(json['deleted_at']),
      budgetAllocation: allocationJson == null
          ? null
          : BudgetAllocationModel.fromJson(allocationJson),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'budget_allocation_id': budgetAllocationId,
      'name': name,
      'type': type.apiValue,
      'amount': amount,
      'transaction_date': transactionDate,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'budget_allocation': budgetAllocation?.toJson(),
    };
  }
}
