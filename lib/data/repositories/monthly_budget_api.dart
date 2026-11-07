import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/monthly_budget_model.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/repositories/parse_helpers.dart';

class MonthlyBudgetApi {
  MonthlyBudgetApi(this._client);

  final ApiClient _client;

  Future<List<MonthlyBudgetModel>> list({
    MonthlyBudgetFilterParams? filters,
  }) async {
    final response = await _client.get<List<MonthlyBudgetModel>>(
      ApiEndpoints.monthlyBudgets,
      query: filters?.toQuery(),
      parser: (data) => parseListOf(data, MonthlyBudgetModel.fromJson),
    );
    return response.data;
  }

  Future<MonthlyBudgetModel> show(int id) async {
    final response = await _client.get<MonthlyBudgetModel>(
      ApiEndpoints.monthlyBudgetById(id),
      parser: (data) => parseObjectOf(data, MonthlyBudgetModel.fromJson),
    );
    return response.data;
  }

  Future<MonthlyBudgetModel> create(CreateMonthlyBudgetPayload payload) async {
    final response = await _client.post<MonthlyBudgetModel>(
      ApiEndpoints.monthlyBudgets,
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, MonthlyBudgetModel.fromJson),
    );
    return response.data;
  }

  Future<MonthlyBudgetModel> update(
    int id,
    UpdateMonthlyBudgetPayload payload,
  ) async {
    final response = await _client.patch<MonthlyBudgetModel>(
      ApiEndpoints.monthlyBudgetById(id),
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, MonthlyBudgetModel.fromJson),
    );
    return response.data;
  }

  Future<String> delete(int id) async {
    final response = await _client.delete(ApiEndpoints.monthlyBudgetById(id));
    return response.message;
  }
}
