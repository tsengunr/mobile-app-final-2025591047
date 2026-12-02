import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Send a GET request and decode the response.
  Future<Map<String, dynamic>> _getJson(
    String endpoint, [
    Map<String, String>? parameters,
  ]) async {
    final url = Uri.parse('$baseUrl/$endpoint')
        .replace(queryParameters: parameters);

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Failed to load data');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Convert a JSON meal list into Meal objects.
  List<Meal> _parseMeals(Map<String, dynamic> data) {
    final meals = data['meals'] as List?;

    if (meals == null) {
      return [];
    }

    return meals
        .map((json) => Meal.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // Fetch all meal categories.
  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('categories.php');
    final categories = data['categories'] as List;

    return categories
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // Fetch meals belonging to a category.
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _getJson('filter.php', {'c': category});

    return _parseMeals(data);
  }

  // Fetch the complete recipe for one meal.
  Future<Meal> fetchMealDetails(String id) async {
    final data = await _getJson('lookup.php', {'i': id});

    final meals = _parseMeals(data);

    if (meals.isEmpty) {
      throw Exception('Meal not found');
    }

    return meals.first;
  }

  // Search for meals by name.
  Future<List<Meal>> searchMeals(String query) async {
    final data = await _getJson('search.php', {'s': query});

    return _parseMeals(data);
  }
}
