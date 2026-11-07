import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/routes/app_routes.dart';

/// Keeps an already signed-in visitor out of the auth forms.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final AuthStore auth = Get.find<AuthStore>();
    if (auth.isAuthenticated.value) {
      return const RouteSettings(name: AppRoutes.dashboard);
    }
    return null;
  }
}
