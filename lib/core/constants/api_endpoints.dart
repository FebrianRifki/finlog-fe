import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl {
    return dotenv.env['API_BASE_URL'] ??
        const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://localhost:8000/api',
        );
  }

  static const String register = '/register';
  static const String login = '/login';
  static const String logout = '/logout';
  static const String me = '/me';

  static const String categories = '/categories';
  static String categoryById(int id) => '/categories/$id';

  static const String allocationItems = '/allocation-items';
  static String allocationItemById(int id) => '/allocation-items/$id';

  static const String monthlyBudgets = '/monthly-budgets';
  static String monthlyBudgetById(int id) => '/monthly-budgets/$id';

  static const String budgetAllocations = '/budget-allocations';
  static String budgetAllocationById(int id) => '/budget-allocations/$id';

  static const String transactions = '/transactions';
  static String transactionById(int id) => '/transactions/$id';
}
