import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:finlog_fe/routes/app_pages.dart';
import 'package:finlog_fe/routes/app_routes.dart';

void main() {
  runApp(const FinLogApp());
}

class FinLogApp extends StatelessWidget {
  const FinLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FinLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A73E8),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
    );
  }
}
