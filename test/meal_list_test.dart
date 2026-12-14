import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/screens/meal_list_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  FakeMealApi({this.includeSecondMeal = false});

  final bool includeSecondMeal;
  String? requestedCategory;
  bool shouldFail = false;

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
    requestedCategory = category;

    if (shouldFail) {
      throw Exception('Network error');
    }

    return [
      const Meal(id: '52772', name: 'Teriyaki Chicken Casserole', imageUrl: ''),
      if (includeSecondMeal)
        const Meal(id: '1', name: 'Chicken Soup', imageUrl: ''),
    ];
  }
}

void main() {
  testWidgets('Tapping a category opens its meals', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Chicken'));
    await tester.pumpAndSettle();

    expect(find.byType(MealListScreen), findsOneWidget);
    expect(api.requestedCategory, 'Chicken');
    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.text('1 recipe found'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Meal list handles errors and retry', (tester) async {
    final api = FakeMealApi(includeSecondMeal: true);
    api.shouldFail = true;

    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(categoryName: 'Chicken', api: api),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed to load meals.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.text('2 recipes found'), findsOneWidget);
  });
}
