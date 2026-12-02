import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client? _client;

  MealApi({http.Client? client}) : _client = client;

  Future<Map<String, dynamic>> _getJson(
    String endpoint, [
    Map<String, String>? parameters,
  ]) async {
    final url = Uri.parse('$baseUrl/$endpoint')
        .replace(queryParameters: parameters);

    final client = _client;

    final request = client == null ? http.get(url) : client.get(url);

    final response = await request.timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Failed to load data: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid API response');
    }

    return data;
  }

  List<Meal> _parseMeals(Map<String, dynamic> data) {
    if (!data.containsKey('meals')) {
      throw const FormatException('Missing meals field');
    }

    final meals = data['meals'];

    if (meals == null) {
      return [];
    }

    if (meals is! List) {
      throw const FormatException('Invalid meals format');
    }

    return meals
        .map((json) => Meal.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('categories.php');
    final categories = data['categories'];

    if (categories is! List) {
      throw const FormatException('Invalid categories format');
    }

    return categories
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _getJson('filter.php', {'c': category});

    return _parseMeals(data);
  }

  Future<Meal> fetchMealDetails(String id) async {
    final data = await _getJson('lookup.php', {'i': id});

    final meals = _parseMeals(data);

    if (meals.isEmpty) {
      throw Exception('Meal not found');
    }

    return meals.first;
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _getJson('search.php', {'s': query});

    return _parseMeals(data);
  }

  Future<Meal> fetchRandomMeal() async {
    final data = await _getJson('random.php');

    final meals = _parseMeals(data);

    if (meals.isEmpty) {
      throw Exception('No random meal found');
    }

    return meals.first;
  }

  // Fetch available cuisine names.
  Future<List<String>> fetchAreas() async {
    final data = await _getJson('list.php', {'a': 'list'});

    final items = data['meals'];

    if (items is! List) {
      throw const FormatException('Invalid areas format');
    }

    final areas = <String>{};

    for (final item in items) {
      final area = item['strArea'];

      if (area is String && area.trim().isNotEmpty) {
        areas.add(area.trim());
      }
    }

    final result = areas.toList();
    result.sort();

    return result;
  }

  // Fetch meals belonging to a geographical area.
  Future<List<Meal>> fetchMealsByArea(String area) async {
    final data = await _getJson('filter.php', {'a': area});

    return _parseMeals(data);
  }
}
