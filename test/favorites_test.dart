import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/favorites_screen.dart';
import 'package:chrome_plate/services/favorites_storage.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/screens/main_screen.dart';

class FakeMealApi extends MealApi {
  @override
  Future<List<Category>> fetchCategories() async {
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
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    return const [
      Meal(id: '52772', name: 'Teriyaki Chicken Casserole', imageUrl: ''),
    ];
  }

  @override
  Future<Meal> fetchMealDetails(String id) async {
    return const Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
      category: 'Chicken',
      area: 'Japanese',
      instructions: 'Cook the chicken.',
      ingredients: ['200 g Chicken'],
    );
  }
}

void main() {
  test('Overlapping favorite changes preserve both recipes', () async {
    const firstMeal = Meal(id: '1', name: 'First recipe', imageUrl: '');
    const secondMeal = Meal(id: '2', name: 'Second recipe', imageUrl: '');

    expect(
      await Future.wait([
        FavoritesStorage().toggleFavorite(firstMeal),
        FavoritesStorage().toggleFavorite(secondMeal),
      ]),
      [true, true],
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final favorites = await FavoritesStorage().loadFavorites();
    expect(favorites.map((meal) => meal.id), unorderedEquals(['1', '2']));
  });

  test('Favorites can be saved, loaded and removed', () async {
    final storage = FavoritesStorage();

    const meal = Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
    );

    expect(await storage.loadFavorites(), isEmpty);
    expect(await storage.isFavorite(meal.id), isFalse);

    expect(await storage.toggleFavorite(meal), isTrue);
    expect(await storage.isFavorite(meal.id), isTrue);

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final newStorage = FavoritesStorage();
    final favorites = await newStorage.loadFavorites();

    expect(favorites.length, 1);
    expect(favorites.first.id, meal.id);
    expect(favorites.first.name, meal.name);

    expect(await newStorage.toggleFavorite(meal), isFalse);
    expect(await storage.loadFavorites(), isEmpty);
  });

  testWidgets('Favorites displays the count for two saved recipes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'favorite_meals': [
        '{"idMeal":"1","strMeal":"Chicken Soup","strMealThumb":""}',
        '{"idMeal":"2","strMeal":"Roast Chicken","strMealThumb":""}',
      ],
    });

    await tester.pumpWidget(const MaterialApp(home: FavoritesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('2 saved recipes'), findsOneWidget);
    expect(find.text('Chicken Soup'), findsOneWidget);
    expect(find.text('Roast Chicken'), findsOneWidget);
  });

  testWidgets('Favorites synchronize between screens', (tester) async {
    await tester.pumpWidget(MaterialApp(home: MainScreen(api: FakeMealApi())));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Chicken'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Teriyaki Chicken Casserole'));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add to favorites'));

    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove from favorites'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    final favoritesTab = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Favorites'),
    );

    await tester.tap(favoritesTab);
    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

    await tester.tap(find.text('Teriyaki Chicken Casserole'));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove from favorites'));

    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('No favorites yet.'), findsOneWidget);
  });
}
