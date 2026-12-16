import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

class ThemeController extends GetxController {
  ThemeController({bool? initialDark})
    : isDark = (initialDark ?? initialDarkMode).obs {
    AppColors.isDarkMode = isDark.value;
  }

  static const String preferenceKey = 'travely_dark_theme';
  static bool initialDarkMode = false;

  final RxBool isDark;

  Future<void> setDarkMode(bool enabled) async {
    isDark.value = enabled;
    initialDarkMode = enabled;
    AppColors.isDarkMode = enabled;
    Get.changeThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(preferenceKey, enabled);
  }

  Future<void> toggle() => setDarkMode(!isDark.value);
}
