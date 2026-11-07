import 'allocation_item_model.dart';
import 'json_utils.dart';
import 'monthly_budget_model.dart';
import 'transaction_model.dart';

class BudgetAllocationModel {
  const BudgetAllocationModel({
    required this.id,
    required this.monthlyBudgetId,
    required this.allocationItemId,
    required this.targetAmount,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.monthlyBudget,
    this.allocationItem,
    this.transactions = const <TransactionModel>[],
  });

  final int id;
  final int monthlyBudgetId;
  final int allocationItemId;
  final int targetAmount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final MonthlyBudgetModel? monthlyBudget;
  final AllocationItemModel? allocationItem;
  final List<TransactionModel> transactions;

  String get itemName => allocationItem?.name ?? 'Pos anggaran';
  String get categoryName => allocationItem?.categoryName ?? '';

  factory BudgetAllocationModel.fromJson(Map<String, dynamic> json) {
    final budgetJson = parseMap(json['monthly_budget']);
    final itemJson = parseMap(json['allocation_item']);
    return BudgetAllocationModel(
      id: parseInt(json['id']),
      monthlyBudgetId: parseInt(json['monthly_budget_id']),
      allocationItemId: parseInt(json['allocation_item_id']),
      targetAmount: parseInt(json['target_amount']),
      createdAt: parseNullableDate(json['created_at']),
      updatedAt: parseNullableDate(json['updated_at']),
      deletedAt: parseNullableDate(json['deleted_at']),
      monthlyBudget:
          budgetJson == null ? null : MonthlyBudgetModel.fromJson(budgetJson),
      allocationItem:
          itemJson == null ? null : AllocationItemModel.fromJson(itemJson),
      transactions: parseList(json['transactions'])
          .whereType<Map>()
          .map((item) => TransactionModel.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'monthly_budget_id': monthlyBudgetId,
      'allocation_item_id': allocationItemId,
      'target_amount': targetAmount,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'monthly_budget': monthlyBudget?.toJson(),
      'allocation_item': allocationItem?.toJson(),
      'transactions': transactions.map((item) => item.toJson()).toList(),
    };
  }
}
