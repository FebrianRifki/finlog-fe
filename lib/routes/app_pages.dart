import 'package:get/get.dart';
import 'package:finlog_fe/modules/home/home_binding.dart';
import 'package:finlog_fe/modules/home/home_view.dart';
import 'package:finlog_fe/routes/app_routes.dart';

abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}

