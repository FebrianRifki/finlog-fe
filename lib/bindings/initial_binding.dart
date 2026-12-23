import 'package:finlog_fe/data/repositories/savings_api.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/network/api_client.dart';
import 'package:finlog_fe/core/network/dio_client.dart';
import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/data/repositories/allocation_item_api.dart';
import 'package:finlog_fe/data/repositories/auth_api.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/category_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';

/// Installs the long-lived services before the first route is resolved.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final ApiClient client = ApiClient(DioClient.instance.dio);

    Get.put<ApiClient>(client, permanent: true);
    Get.put<SavingsApi>(SavingsApi(client), permanent: true);
    Get.put<AuthApi>(AuthApi(client), permanent: true);
    Get.put<CategoryApi>(CategoryApi(client), permanent: true);
    Get.put<AllocationItemApi>(AllocationItemApi(client), permanent: true);
    Get.put<MonthlyBudgetApi>(MonthlyBudgetApi(client), permanent: true);
    Get.put<BudgetAllocationApi>(
      BudgetAllocationApi(client),
      permanent: true,
    );
    Get.put<TransactionApi>(TransactionApi(client), permanent: true);

    Get.put<AuthStore>(AuthStore(Get.find<AuthApi>()), permanent: true);
    Get.put<PeriodStore>(PeriodStore(), permanent: true);
  }
}
