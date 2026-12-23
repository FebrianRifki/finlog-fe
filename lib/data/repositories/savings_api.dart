import 'dart:math';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/data/models/savings.dart';
import 'parse_helpers.dart';

class SavingsApi {
  SavingsApi(this._client);
  final ApiClient _client;
  static const path = '/saving-goals';
  Future<FinancialSummary?> summary(String month) async {
    try {
      return (await _client.get<FinancialSummary>('/financial-summary',
              query: {'month': month},
              parser: (data) => parseObjectOf(data, FinancialSummary.fromJson)))
          .data;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<SavingGoal>> goals() async =>
      (await _client.get<List<SavingGoal>>(path,
              parser: (data) => parseListOf(data, SavingGoal.fromJson)))
          .data;
  Future<SavingGoal> goal(int id) async =>
      (await _client.get<SavingGoal>('$path/$id',
              parser: (data) => parseObjectOf(data, SavingGoal.fromJson)))
          .data;
  Future<List<SavingMovement>> history([int? id]) async {
    try {
      return (await _client.get<List<SavingMovement>>(
              id == null ? '/saving-transactions' : '$path/$id/transactions',
              parser: (data) => parseListOf(data, SavingMovement.fromJson)))
          .data;
    } on ApiException catch (e) {
      if (e.statusCode == 404 && id == null) return [];
      rethrow;
    }
  }

  Future<void> save(Map<String, dynamic> values,
      {int? id, int? allocation}) async {
    if (id != null) {
      await _client.patchRaw('$path/$id', data: values);
    } else {
      await _client.postRaw(
          allocation == null
              ? path
              : '/budget-allocations/$allocation/convert-to-saving',
          data: values);
    }
  }

  Future<void> action(int id, String action,
      {Map<String, dynamic>? data}) async {
    if (action == 'delete') {
      await _client.delete('$path/$id');
    } else {
      await _client.postRaw('$path/$id/$action', data: data);
    }
  }

  static String requestKey() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20)
    ].join('-');
  }
}
