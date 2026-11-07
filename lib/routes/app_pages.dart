import 'package:get/get.dart';

import 'package:finlog_fe/modules/auth/auth_bindings.dart';
import 'package:finlog_fe/modules/auth/login_view.dart';
import 'package:finlog_fe/modules/auth/register_view.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_binding.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_view.dart';
import 'package:finlog_fe/modules/plan/plan_binding.dart';
import 'package:finlog_fe/modules/plan/plan_view.dart';
import 'package:finlog_fe/routes/app_routes.dart';
import 'package:finlog_fe/routes/auth_middleware.dart';
import 'package:finlog_fe/routes/guest_middleware.dart';

abstract class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      middlewares: <GetMiddleware>[GuestMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      middlewares: <GetMiddleware>[GuestMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.plan,
      page: () => const PlanView(),
      binding: PlanBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware()],
    ),
  ];
}
