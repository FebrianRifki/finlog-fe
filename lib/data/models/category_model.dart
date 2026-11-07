import 'allocation_item_model.dart';
import 'json_utils.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.allocations = const <AllocationItemModel>[],
  });

  final int id;
  final int userId;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final List<AllocationItemModel> allocations;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: parseInt(json['id']),
      userId: parseInt(json['user_id']),
      name: parseString(json['name']),
      createdAt: parseNullableDate(json['created_at']),
      updatedAt: parseNullableDate(json['updated_at']),
      deletedAt: parseNullableDate(json['deleted_at']),
      allocations: parseList(json['allocations'] ?? json['allocation_items'])
          .whereType<Map>()
          .map((item) => AllocationItemModel.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'name': name,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'allocations': allocations.map((item) => item.toJson()).toList(),
    };
  }
}
