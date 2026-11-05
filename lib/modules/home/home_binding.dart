import 'package:get/get.dart';
import 'package:finlog_fe/data/repositories/user_repository.dart';
import 'package:finlog_fe/modules/home/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => UserRepository());
    Get.lazyPut(() => HomeController(Get.find<UserRepository>()));
  }
}

