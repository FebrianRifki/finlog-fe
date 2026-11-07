import 'package:get/get.dart';

import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(
      () => DashboardController(
        Get.find<MonthlyBudgetApi>(),
        Get.find<BudgetAllocationApi>(),
        Get.find<TransactionApi>(),
        Get.find<PeriodStore>(),
      ),
    );
  }
}
