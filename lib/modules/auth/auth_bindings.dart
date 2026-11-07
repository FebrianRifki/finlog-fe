import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/modules/auth/login_controller.dart';
import 'package:finlog_fe/modules/auth/register_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController(Get.find<AuthStore>()));
  }
}

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RegisterController>(
      () => RegisterController(Get.find<AuthStore>()),
    );
  }
}
