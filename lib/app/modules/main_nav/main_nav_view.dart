import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/travely_bottom_nav.dart';
import '../about/about_view.dart';
import '../favorites/favorites_view.dart';
import '../translator/translator_view.dart';
import 'main_nav_controller.dart';

/// Main application shell hosting the 3 bottom-navigation tabs.
class MainNavView extends GetView<MainNavController> {
  const MainNavView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            TranslatorView(),
            FavoritesView(),
            AboutView(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => TravelyBottomNav(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }
}
