import 'package:get/get.dart';

import 'package:finlog_fe/core/period/period_store.dart';
import 'package:finlog_fe/data/repositories/allocation_item_api.dart';
import 'package:finlog_fe/data/repositories/budget_allocation_api.dart';
import 'package:finlog_fe/data/repositories/category_api.dart';
import 'package:finlog_fe/data/repositories/monthly_budget_api.dart';
import 'package:finlog_fe/data/repositories/transaction_api.dart';
import 'package:finlog_fe/modules/plan/plan_controller.dart';

class PlanBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlanController>(
      () => PlanController(
        Get.find<CategoryApi>(),
        Get.find<AllocationItemApi>(),
        Get.find<MonthlyBudgetApi>(),
        Get.find<BudgetAllocationApi>(),
        Get.find<TransactionApi>(),
        Get.find<PeriodStore>(),
      ),
    );
  }
}
