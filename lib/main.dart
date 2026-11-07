import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:finlog_fe/bindings/initial_binding.dart';
import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/network/dio_client.dart';
import 'package:finlog_fe/core/storage/token_storage.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/routes/app_pages.dart';
import 'package:finlog_fe/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Gracefully fallback to default URL if .env is not found
  }

  await TokenStorage.instance.init();
  await initializeDateFormatting('id');

  InitialBinding().dependencies();

  final AuthStore auth = Get.find<AuthStore>();
  DioClient.instance.onUnauthorized = auth.handleUnauthorized;
  await auth.restoreSession();

  runApp(
    FinLogApp(
      initialRoute:
          auth.isAuthenticated.value ? AppRoutes.dashboard : AppRoutes.login,
    ),
  );
}

class FinLogApp extends StatelessWidget {
  const FinLogApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FinLog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('id', 'ID'),
      fallbackLocale: const Locale('id', 'ID'),
      supportedLocales: const <Locale>[Locale('id', 'ID')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
