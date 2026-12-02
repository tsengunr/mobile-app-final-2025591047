import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  static const String _key = 'favorite_meals';

  // Retrieve all saved meals.
  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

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

  // Add or remove a favorite.
  Future<bool> toggleFavorite(Meal meal) async {
    final favorites = await loadFavorites();

    final exists = favorites.any((item) => item.id == meal.id);

    if (exists) {
      favorites.removeWhere((item) => item.id == meal.id);
    } else {
      favorites.add(meal);
    }

    await _saveFavorites(favorites);

    return !exists;
  }

  // Convert meals into JSON strings and save them.
  Future<void> _saveFavorites(List<Meal> favorites) async {
    final prefs = await SharedPreferences.getInstance();

    final savedMeals = favorites.map((meal) {
      return jsonEncode({
        'idMeal': meal.id,
        'strMeal': meal.name,
        'strMealThumb': meal.imageUrl,
      });
    }).toList();

    final success = await prefs.setStringList(_key, savedMeals);

    if (!success) {
      await prefs.reload();
      throw Exception('Failed to save favorites');
    }
  }
}
