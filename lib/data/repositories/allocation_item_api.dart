import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/models/allocation_item_model.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/repositories/parse_helpers.dart';

class AllocationItemApi {
  AllocationItemApi(this._client);

  final ApiClient _client;

  Future<List<AllocationItemModel>> list({
    AllocationItemFilterParams? filters,
  }) async {
    final response = await _client.get<List<AllocationItemModel>>(
      ApiEndpoints.allocationItems,
      query: filters?.toQuery(),
      parser: (data) => parseListOf(data, AllocationItemModel.fromJson),
    );
    return response.data;
  }

  Future<AllocationItemModel> show(int id) async {
    final response = await _client.get<AllocationItemModel>(
      ApiEndpoints.allocationItemById(id),
      parser: (data) => parseObjectOf(data, AllocationItemModel.fromJson),
    );
    return response.data;
  }

  Future<AllocationItemModel> create(
    CreateAllocationItemPayload payload,
  ) async {
    final response = await _client.post<AllocationItemModel>(
      ApiEndpoints.allocationItems,
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, AllocationItemModel.fromJson),
    );
    return response.data;
  }

  Future<AllocationItemModel> update(
    int id,
    UpdateAllocationItemPayload payload,
  ) async {
    final response = await _client.patch<AllocationItemModel>(
      ApiEndpoints.allocationItemById(id),
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, AllocationItemModel.fromJson),
    );
    return response.data;
  }

  Future<String> delete(int id) async {
    final response = await _client.delete(ApiEndpoints.allocationItemById(id));
    return response.message;
  }
}
