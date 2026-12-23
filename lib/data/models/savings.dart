import 'json_utils.dart';

class SavingGoal {
  final int id, target, balance;
  final String name;
  final String? date, note;
  final bool archived;
  SavingGoal.fromJson(Map<String, dynamic> j)
      : id = parseInt(j['id']),
        name = parseString(j['name']),
        target = parseInt(j['target_amount']),
        balance = parseInt(j['balance']),
        date = j['target_date'],
        note = j['description'],
        archived = j['archived_at'] != null;
}

class SavingMovement {
  final int id, amount;
  final int? reversal;
  final String name;
  final String? note;
  final DateTime date;
  final bool deposit;
  SavingMovement.fromJson(Map<String, dynamic> j)
      : id = parseInt(j['id']),
        amount = parseInt(j['amount']),
        reversal = parseNullableInt(j['reversal_of']),
        name = parseString(j['goal_name']),
        note = j['description'],
        date = DateTime.parse(j['transaction_date']),
        deposit = j['type'] == 'deposit';
  String get label => reversal != null
      ? 'Koreksi'
      : deposit
          ? 'Setor tabungan'
          : 'Tarik tabungan';
}

class FinancialSummary {
  final Set<int> convertedItems;
  final int opening, available, savings, assets, deposits, withdrawals;
  FinancialSummary.fromJson(Map<String, dynamic> j)
      : convertedItems =
            parseList(j['converted_item_ids']).map((v) => parseInt(v)).toSet(),
        opening = parseInt(j['opening_balance']),
        available = parseInt(j['available_balance']),
        savings = parseInt(j['total_savings']),
        assets = parseInt(j['total_assets']),
        deposits = parseInt(j['saving_deposits']),
        withdrawals = parseInt(j['saving_withdrawals']);
}
