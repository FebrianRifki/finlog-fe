import 'budget_allocation_model.dart';
import 'json_utils.dart';

class MonthlyBudgetModel {
  const MonthlyBudgetModel({
    required this.id,
    required this.userId,
    required this.period,
    required this.incomeAmount,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.budgetAllocations = const <BudgetAllocationModel>[],
  });

  final int id;
  final int userId;
  final String period;
  final int incomeAmount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final List<BudgetAllocationModel> budgetAllocations;

  DateTime get periodDate {
    return DateTime.tryParse(period) ?? DateTime.now();
  }

  factory MonthlyBudgetModel.fromJson(Map<String, dynamic> json) {
    return MonthlyBudgetModel(
      id: parseInt(json['id']),
      userId: parseInt(json['user_id']),
      period: parseString(json['period']),
      incomeAmount: parseInt(json['income_amount']),
      createdAt: parseNullableDate(json['created_at']),
      updatedAt: parseNullableDate(json['updated_at']),
      deletedAt: parseNullableDate(json['deleted_at']),
      budgetAllocations: parseList(json['budget_allocations'])
          .whereType<Map>()
          .map((item) => BudgetAllocationModel.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'period': period,
      'income_amount': incomeAmount,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'budget_allocations':
          budgetAllocations.map((item) => item.toJson()).toList(),
    };
  }
}
