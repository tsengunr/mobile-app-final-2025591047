import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/meal_list_screen.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  String? requestedId;
  bool shouldFail = false;

  @override
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    return const [
      Meal(id: '52772', name: 'Teriyaki Chicken Casserole', imageUrl: ''),
    ];
  }

  @override
  Future<Meal> fetchMealDetails(String id) async {
    requestedId = id;

    if (shouldFail) {
      throw Exception('Network error');
    }

    return const Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
      category: 'Chicken',
      area: 'Japanese',
      instructions: 'Cook the chicken.',
      ingredients: ['200 g Chicken', '2 tbsp Soy Sauce'],
    );
  }
}

void main() {
  testWidgets('Tapping a meal opens its complete recipe', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(categoryName: 'Chicken', api: api),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Teriyaki Chicken Casserole'));

    await tester.pumpAndSettle();

    expect(find.byType(MealDetailScreen), findsOneWidget);
    expect(api.requestedId, '52772');

    expect(find.text('Recipe Details'), findsOneWidget);
    expect(find.text('Category: Chicken'), findsOneWidget);
    expect(find.text('Area: Japanese'), findsOneWidget);
    expect(find.text('• 200 g Chicken'), findsOneWidget);
    expect(find.text('• 2 tbsp Soy Sauce'), findsOneWidget);
    expect(find.text('Cook the chicken.'), findsOneWidget);
  });

  testWidgets('Recipe details handle errors and retry', (tester) async {
    final api = FakeMealApi();
    api.shouldFail = true;

    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(mealId: '52772', api: api),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed to load recipe.'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

    expect(find.text('Retry'), findsNothing);
  });
}
