import 'package:chrome_plate/services/meal_api.dart';

Future<void> main() async {
  final api = MealApi();

  try {
    final categories = await api.fetchCategories();
    print('Categories: ${categories.length}');
    print('First category: ${categories.first.name}');

    final meals = await api.fetchMealsByCategory('Chicken');
    print('Chicken meals: ${meals.length}');

    final meal = await api.fetchMealDetails('52772');
    print('Meal: ${meal.name}');
    print('Ingredients: ${meal.ingredients}');

    final results = await api.searchMeals('Pasta');
    print('Search results: ${results.length}');

    final empty = await api.searchMeals('xyz123abc');
    print('Empty search results: ${empty.length}');
  } catch (error) {
    print('Error: $error');
  }
}
