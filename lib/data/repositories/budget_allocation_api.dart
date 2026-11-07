import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/repositories/parse_helpers.dart';

class BudgetAllocationApi {
  BudgetAllocationApi(this._client);

  final ApiClient _client;

  Future<List<BudgetAllocationModel>> list({
    BudgetAllocationFilterParams? filters,
  }) async {
    final response = await _client.get<List<BudgetAllocationModel>>(
      ApiEndpoints.budgetAllocations,
      query: filters?.toQuery(),
      parser: (data) => parseListOf(data, BudgetAllocationModel.fromJson),
    );
    return response.data;
  }

  Future<BudgetAllocationModel> show(int id) async {
    final response = await _client.get<BudgetAllocationModel>(
      ApiEndpoints.budgetAllocationById(id),
      parser: (data) => parseObjectOf(data, BudgetAllocationModel.fromJson),
    );
    return response.data;
  }

  Future<BudgetAllocationModel> create(
    CreateBudgetAllocationPayload payload,
  ) async {
    final response = await _client.post<BudgetAllocationModel>(
      ApiEndpoints.budgetAllocations,
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, BudgetAllocationModel.fromJson),
    );
    return response.data;
  }

  Future<BudgetAllocationModel> update(
    int id,
    UpdateBudgetAllocationPayload payload,
  ) async {
    final response = await _client.patch<BudgetAllocationModel>(
      ApiEndpoints.budgetAllocationById(id),
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, BudgetAllocationModel.fromJson),
    );
    return response.data;
  }

  Future<String> delete(int id) async {
    final response =
        await _client.delete(ApiEndpoints.budgetAllocationById(id));
    return response.message;
  }
}
