import 'budget_allocation_model.dart';
import 'category_model.dart';
import 'json_utils.dart';

class AllocationItemModel {
  const AllocationItemModel({
    required this.id,
    required this.categoryId,
    required this.name,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.category,
    this.budgetAllocations = const <BudgetAllocationModel>[],
  });

  final int id;
  final int categoryId;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final CategoryModel? category;
  final List<BudgetAllocationModel> budgetAllocations;

  String get categoryName => category?.name ?? '';

  factory AllocationItemModel.fromJson(Map<String, dynamic> json) {
    final categoryJson = parseMap(json['category']);
    return AllocationItemModel(
      id: parseInt(json['id']),
      categoryId: parseInt(json['category_id']),
      name: parseString(json['name']),
      createdAt: parseNullableDate(json['created_at']),
      updatedAt: parseNullableDate(json['updated_at']),
      deletedAt: parseNullableDate(json['deleted_at']),
      category:
          categoryJson == null ? null : CategoryModel.fromJson(categoryJson),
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
      'category_id': categoryId,
      'name': name,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'category': category?.toJson(),
      'budget_allocations':
          budgetAllocations.map((item) => item.toJson()).toList(),
    };
  }
}
