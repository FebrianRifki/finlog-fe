import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/routes/app_routes.dart';

/// Sends visitors without a session to the sign-in screen.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final AuthStore auth = Get.find<AuthStore>();
    if (!auth.isAuthenticated.value) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}
