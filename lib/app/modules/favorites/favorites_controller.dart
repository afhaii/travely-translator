import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/models/favorite_phrase.dart';
import '../../data/services/app_exception.dart';
import '../../data/services/favorite_service.dart';
import '../auth/auth_controller.dart';

class FavoritesController extends GetxController {
  FavoritesController({
    required this._favoriteService,
    required this._authController,
  });

  final FavoriteService _favoriteService;
  final AuthController _authController;

  int _loadVersion = 0;
  final searchController = TextEditingController();

  final RxList<FavoritePhrase> allFavorites = <FavoritePhrase>[].obs;
  final RxString selectedCategory = FavoriteCategories.all.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString statusMessage = RxnString();

  int get _activeUserId => _authController.currentUser.value?.id ?? 0;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  List<FavoritePhrase> get filteredFavorites {
    final category = selectedCategory.value;
    final query = searchQuery.value.trim().toLowerCase();

    return allFavorites.where((phrase) {
      final matchesCategory =
          category == FavoriteCategories.all || phrase.category == category;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return phrase.sourceText.toLowerCase().contains(query) ||
          phrase.translatedText.toLowerCase().contains(query) ||
          phrase.category.toLowerCase().contains(query) ||
          phrase.sourceLanguage.toLowerCase().contains(query) ||
          phrase.targetLanguage.toLowerCase().contains(query);
    }).toList();
  }

  void setCategory(String category) {
    selectedCategory.value = category;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  Future<void> loadFavorites() async {
    final version = ++_loadVersion;
    if (_activeUserId <= 0) {
      allFavorites.clear();
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final items = await _favoriteService.getFavorites(userId: _activeUserId);
      if (version == _loadVersion) allFavorites.assignAll(items);
    } on UnauthorizedException {
      await _authController.logout();
    } on AppException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load saved phrases.';
    } finally {
      if (version == _loadVersion) isLoading.value = false;
    }
  }

  Future<bool> createFavorite({
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  }) async {
    if (_activeUserId <= 0) {
      errorMessage.value = 'Please log in to save favorites.';
      return false;
    }

    if (isSaving.value) return false;
    isSaving.value = true;
    errorMessage.value = null;
    try {
      final created = await _favoriteService.createFavorite(
        userId: _activeUserId,
        sourceText: sourceText,
        translatedText: translatedText,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        category: category,
      );
      // A pending refresh may still contain the list from before this save.
      if (isLoading.value) {
        await loadFavorites();
      }
      if (isClosed || created.userId != _activeUserId) return false;
      allFavorites.value = [
        created,
        ...allFavorites.where((item) => item.id != created.id),
      ];
      searchController.clear();
      searchQuery.value = '';
      selectedCategory.value = FavoriteCategories.all;
      statusMessage.value = 'Your saved phrase is ready to use.';
      return true;
    } on UnauthorizedException {
      await _authController.logout();
      return false;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to save favorite phrase.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateFavorite({
    required int id,
    required String sourceText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String category,
  }) async {
    if (_activeUserId <= 0) return false;

    if (isSaving.value) return false;
    isSaving.value = true;
    errorMessage.value = null;
    try {
      final updated = await _favoriteService.updateFavorite(
        userId: _activeUserId,
        id: id,
        sourceText: sourceText,
        translatedText: translatedText,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        category: category,
      );
      final idx = allFavorites.indexWhere((item) => item.id == id);
      if (idx != -1) {
        allFavorites[idx] = updated;
      }
      statusMessage.value = 'Favorite phrase updated.';
      return true;
    } on UnauthorizedException {
      await _authController.logout();
      return false;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to update favorite phrase.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteFavorite(int id) async {
    if (_activeUserId <= 0) return false;

    errorMessage.value = null;
    try {
      await _favoriteService.deleteFavorite(userId: _activeUserId, id: id);
      allFavorites.removeWhere((item) => item.id == id);
      statusMessage.value = 'Favorite phrase removed.';
      return true;
    } on UnauthorizedException {
      await _authController.logout();
      return false;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to delete favorite phrase.';
      return false;
    }
  }

  Future<void> copyPhrase(FavoritePhrase phrase) async {
    await Clipboard.setData(ClipboardData(text: phrase.translatedText));
    statusMessage.value = 'Copied "${phrase.translatedText}" to clipboard.';
  }

  void clearStatus() {
    statusMessage.value = null;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
