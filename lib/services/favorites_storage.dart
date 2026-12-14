import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  static const String _key = 'favorite_meals';
  static Completer<void>? _pendingWrite;

  Future<List<Meal>> loadFavorites() async {
    await _pendingWrite?.future;
    final prefs = await SharedPreferences.getInstance();
    return _readFavorites(prefs);
  }

  List<Meal> _readFavorites(SharedPreferences prefs) {
    final savedMeals = prefs.getStringList(_key) ?? [];

    return savedMeals.map((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;

      return Meal.fromJson(json);
    }).toList();
  }

  // Check whether a meal is already saved.
  Future<bool> isFavorite(String id) async {
    final favorites = await loadFavorites();

    return favorites.any((meal) => meal.id == id);
  }

  Future<bool> toggleFavorite(Meal meal) async {
    // Each change reads the result of the previous write, even across screens.
    final previousWrite = _pendingWrite;
    final currentWrite = Completer<void>();
    _pendingWrite = currentWrite;

    try {
      await previousWrite?.future;
      return await _toggleFavorite(meal);
    } finally {
      if (_pendingWrite == currentWrite) {
        _pendingWrite = null;
      }
      currentWrite.complete();
    }
  }

  Future<bool> _toggleFavorite(Meal meal) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = _readFavorites(prefs);

    final exists = favorites.any((item) => item.id == meal.id);

    if (exists) {
      favorites.removeWhere((item) => item.id == meal.id);
    } else {
      favorites.add(meal);
    }

    await _saveFavorites(prefs, favorites);

    return !exists;
  }

  Future<void> _saveFavorites(
    SharedPreferences prefs,
    List<Meal> favorites,
  ) async {
    final savedMeals = favorites.map((meal) {
      return jsonEncode({
        'idMeal': meal.id,
        'strMeal': meal.name,
        'strMealThumb': meal.imageUrl,
      });
    }).toList();

    try {
      final success = await prefs.setStringList(_key, savedMeals);
      if (!success) {
        throw Exception('Failed to save favorites');
      }
    } catch (_) {
      await prefs.reload();
      rethrow;
    }
  }
}
