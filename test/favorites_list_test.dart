import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travely/app/data/models/user_model.dart';
import 'package:travely/app/data/services/favorite_service.dart';
import 'package:travely/app/data/services/token_storage.dart';
import 'package:travely/app/data/services/auth_service.dart';
import 'package:travely/app/modules/auth/auth_controller.dart';
import 'package:travely/app/modules/favorites/favorites_controller.dart';
import 'package:travely/app/modules/favorites/favorites_view.dart';
import 'package:travely/app/core/theme/app_theme.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('Multiple favorites, search and reload (dark: $dark)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      Get.testMode = true;
      addTearDown(() => Get.reset());
      final auth = AuthController(
        authService: MockAuthService(tokenStorage: TokenStorage()),
      );
      auth.currentUser.value = const UserModel(
        id: 1,
        name: 'Demo',
        email: 'a@example.test',
      );
      final c = Get.put(
        FavoritesController(
          favoriteService: LocalFavoriteService(seedStarterPhrases: false),
          authController: auth,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          home: const RepaintBoundary(
            key: Key('search_pixels'),
            child: Scaffold(body: FavoritesView()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> add(String name, String category) async {
        final ok = await c.createFavorite(
          sourceText: name,
          translatedText: 'ID $name',
          sourceLanguage: 'English',
          targetLanguage: 'Indonesian',
          category: category,
        );
        expect(ok, isTrue, reason: c.errorMessage.value);
        await tester.pumpAndSettle();
      }

      await add('One', 'General');
      await add('Two', 'Hotel');
      expect(c.allFavorites.map((f) => f.sourceText), ['Two', 'One']);
      expect(find.text('2 phrases'), findsOneWidget);
      final search = find.byKey(const Key('favorites_search_field'));
      await tester.enterText(search, 'Two');
      await tester.pumpAndSettle();
      expect(find.text('1 phrase'), findsOneWidget);
      expect(c.filteredFavorites.single.sourceText, 'Two');
      // Check painted glyphs rather than just the configured TextStyle.
      final editable = find.descendant(
        of: search,
        matching: find.byType(EditableText),
      );
      final render = tester.state<EditableTextState>(editable).renderEditable;
      expect(render.size.width, greaterThan(100));
      final box = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('search_pixels')),
      );
      final origin = render.localToGlobal(Offset.zero, ancestor: box);
      final pixels = await tester.runAsync(() async {
        final image = await box.toImage();
        final bytes = await image.toByteData();
        var count = 0;
        for (
          var y = origin.dy.ceil();
          y < origin.dy + render.size.height;
          y++
        ) {
          for (var x = origin.dx.ceil() + 2; x < origin.dx + 40; x++) {
            final red = bytes!.getUint8(4 * (y * image.width + x));
            if (dark ? red > 180 : red < 75) count++;
          }
        }
        image.dispose();
        return count;
      });
      expect(pixels, greaterThan(45));
      await tester.enterText(search, 'missing');
      await tester.pumpAndSettle();
      expect(find.text('No matching phrases'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('2 phrases'), findsOneWidget);
      await tester.enterText(search, 'Two');
      c.setCategory('Hotel');
      await add('Three', 'General');
      expect(find.text('3 phrases'), findsOneWidget);
      expect(c.searchController.text, isEmpty);
      await c.loadFavorites();
      await tester.pumpAndSettle();
      expect(c.allFavorites.length, 3);
    });
  }
}
