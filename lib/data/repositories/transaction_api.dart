import 'package:finlog_fe/core/constants/api_endpoints.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/data/models/filters.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/data/repositories/parse_helpers.dart';

class TransactionApi {
  TransactionApi(this._client);

  final ApiClient _client;

  Future<List<TransactionModel>> list({
    TransactionFilterParams? filters,
  }) async {
    final response = await _client.get<List<TransactionModel>>(
      ApiEndpoints.transactions,
      query: filters?.toQuery(),
      parser: (data) => parseListOf(data, TransactionModel.fromJson),
    );
    return response.data;
  }

  Future<TransactionModel> show(int id) async {
    final response = await _client.get<TransactionModel>(
      ApiEndpoints.transactionById(id),
      parser: (data) => parseObjectOf(data, TransactionModel.fromJson),
    );
    return response.data;
  }

  Future<TransactionModel> create(CreateTransactionPayload payload) async {
    final response = await _client.post<TransactionModel>(
      ApiEndpoints.transactions,
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, TransactionModel.fromJson),
    );
    return response.data;
  }

  Future<TransactionModel> update(
    int id,
    UpdateTransactionPayload payload,
  ) async {
    final response = await _client.patch<TransactionModel>(
      ApiEndpoints.transactionById(id),
      data: payload.toJson(),
      parser: (data) => parseObjectOf(data, TransactionModel.fromJson),
    );
    return response.data;
  }

  Future<String> delete(int id) async {
    final response = await _client.delete(ApiEndpoints.transactionById(id));
    return response.message;
  }
}
