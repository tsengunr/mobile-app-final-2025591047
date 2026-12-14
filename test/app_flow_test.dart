import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/main.dart';
import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';
import 'package:chrome_plate/services/favorites_storage.dart';
import 'package:chrome_plate/services/meal_api.dart';

const testMeal = Meal(
  id: '52772',
  name: 'Teriyaki Chicken Casserole',
  imageUrl: '',
  category: 'Chicken',
  area: 'Japanese',
  instructions: 'Cook the chicken.',
  ingredients: ['200 g Chicken', '2 tbsp Soy Sauce'],
);

class FakeMealApi extends MealApi {
  int categoryRequests = 0;
  int searchRequests = 0;

  @override
  Future<List<Category>> fetchCategories() async {
    categoryRequests++;

    return const [
      Category(
        id: '1',
        name: 'Chicken',
        imageUrl: '',
        description: 'Chicken recipes',
      ),
    ];
  }

  @override
  Future<List<Meal>> searchMeals(String query) async {
    searchRequests++;

    if (query.toLowerCase().contains('chicken')) {
      return const [testMeal];
    }

    return [];
  }

  @override
  Future<Meal> fetchMealDetails(String id) async {
    if (id != testMeal.id) {
      throw Exception('Meal not found');
    }

    return testMeal;
  }
}

// Navigate using the bottom navigation bar.
Future<void> openTab(WidgetTester tester, String label) async {
  final destination = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  await tester.tap(destination);
  await tester.pumpAndSettle();
}

// Search for a recipe.
Future<void> searchForChicken(WidgetTester tester) async {
  await openTab(tester, 'Search');

  await tester.enterText(find.byType(TextField), 'Chicken');

  await tester.tap(find.byTooltip('Search meals'));

  await tester.pumpAndSettle();
}

// Open the matching recipe.
Future<void> openRecipe(WidgetTester tester) async {
  final recipe = find.text(testMeal.name);

  await tester.ensureVisible(recipe);
  await tester.pumpAndSettle();

  await tester.tap(recipe);
  await tester.pumpAndSettle();

  expect(find.byType(MealDetailScreen), findsOneWidget);
}

void main() {
  testWidgets('Search results survive bottom navigation changes', (
    tester,
  ) async {
    final api = FakeMealApi();

    await tester.pumpWidget(ChromePlateApp(api: api));

    await tester.pumpAndSettle();

    await searchForChicken(tester);

    expect(find.text(testMeal.name), findsOneWidget);

    expect(api.searchRequests, 1);

    await openTab(tester, 'Home');
    await openTab(tester, 'Search');

    expect(find.text(testMeal.name), findsOneWidget);

    final field = tester.widget<TextField>(find.byType(TextField));

    expect(field.controller?.text, 'Chicken');

    // Navigation should not repeat API requests.
    expect(api.searchRequests, 1);
    expect(api.categoryRequests, 1);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Favorites synchronize across application screens', (
    tester,
  ) async {
    final api = FakeMealApi();
    final storage = FavoritesStorage();

    await tester.pumpWidget(ChromePlateApp(api: api));

    await tester.pumpAndSettle();

    // Search and open the recipe.
    await searchForChicken(tester);
    await openRecipe(tester);

    // Add to favorites.
    await tester.tap(find.byTooltip('Add to favorites'));

    await tester.pumpAndSettle();

    expect(await storage.isFavorite(testMeal.id), isTrue);

    expect(find.byTooltip('Remove from favorites'), findsOneWidget);

    // Return to Search.
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify the recipe appears in Favorites.
    await openTab(tester, 'Favorites');

    expect(find.text(testMeal.name), findsOneWidget);

    expect(find.text('1 saved recipe'), findsOneWidget);

    // Open the saved recipe.
    await openRecipe(tester);

    expect(find.byTooltip('Remove from favorites'), findsOneWidget);

    // Remove the saved recipe.
    await tester.tap(find.byTooltip('Remove from favorites'));

    await tester.pumpAndSettle();

    expect(await storage.isFavorite(testMeal.id), isFalse);

    // Return to Favorites.
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('No favorites yet.'), findsOneWidget);
    expect(find.text('0 saved recipes'), findsOneWidget);

    expect(find.text(testMeal.name), findsNothing);

    expect(await storage.loadFavorites(), isEmpty);

    expect(tester.takeException(), isNull);
  });
}
