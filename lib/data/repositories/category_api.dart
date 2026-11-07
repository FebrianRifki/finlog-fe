import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/models/category_model.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/repositories/parse_helpers.dart';

class CategoryApi {
  CategoryApi(this._client);

  final ApiClient _client;

  Future<List<CategoryModel>> list() async {
    final response = await _client.get<List<CategoryModel>>(
      ApiEndpoints.categories,
      parser: (data) => parseListOf(data, CategoryModel.fromJson),
    );
    return response.data;
  }

  Future<CategoryModel> show(int id) async {
    final response = await _client.get<CategoryModel>(
      ApiEndpoints.categoryById(id),
      parser: (data) => parseObjectOf(data, CategoryModel.fromJson),
    );
    return response.data;
  }

  Future<CategoryModel> create(CreateCategoryPayload payload) async {
    final response = await _client.post<CategoryModel>(
      ApiEndpoints.categories,
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, CategoryModel.fromJson),
    );
    return response.data;
  }

  Future<CategoryModel> update(
    int id,
    UpdateCategoryPayload payload,
  ) async {
    final response = await _client.put<CategoryModel>(
      ApiEndpoints.categoryById(id),
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, CategoryModel.fromJson),
    );
    return response.data;
  }

  Future<String> delete(int id) async {
    final response = await _client.delete(ApiEndpoints.categoryById(id));
    return response.message;
  }
}
