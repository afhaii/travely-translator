import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/bindings/initial_binding.dart';
import 'app/core/config/app_config.dart';
import 'app/core/theme/app_colors.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/theme/theme_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  ThemeController.initialDarkMode =
      preferences.getBool(ThemeController.preferenceKey) ?? false;
  AppColors.isDarkMode = ThemeController.initialDarkMode;
  runApp(const TravelyApp());
}

class TravelyApp extends StatelessWidget {
  const TravelyApp({
    super.key,
    this.initialBinding,
    this.initialRoute = Routes.splash,
  });

  final Bindings? initialBinding;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeController.initialDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,
      initialBinding: initialBinding ?? InitialBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
