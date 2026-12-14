import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/search_screen.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  FakeMealApi({this.includeSecondMeal = false});

  final bool includeSecondMeal;
  String? requestedQuery;
  String? requestedId;
  bool shouldFail = false;

  @override
  Future<List<Meal>> searchMeals(String query) async {
    requestedQuery = query;

    if (shouldFail) {
      throw Exception('Network error');
    }

    if (query.toLowerCase() != 'chicken') {
      return [];
    }

    return [
      const Meal(id: '52772', name: 'Teriyaki Chicken Casserole', imageUrl: ''),
      if (includeSecondMeal)
        const Meal(id: '1', name: 'Chicken Soup', imageUrl: ''),
    ];
  }

  @override
  Future<Meal> fetchMealDetails(String id) async {
    requestedId = id;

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
  testWidgets('Search displays results and opens recipe', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: SearchScreen(api: api)));

    expect(find.text('Enter a meal name to search.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.tap(find.byTooltip('Search meals'));
    await tester.pumpAndSettle();

    expect(api.requestedQuery, 'Chicken');

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.text('1 result for "Chicken"'), findsOneWidget);

    await tester.tap(find.text('Teriyaki Chicken Casserole'));

    await tester.pumpAndSettle();

    expect(find.byType(MealDetailScreen), findsOneWidget);
    expect(api.requestedId, '52772');
  });

  testWidgets('Search handles empty results', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: SearchScreen(api: api)));

    await tester.enterText(find.byType(TextField), 'xyz123abc');

    await tester.tap(find.byTooltip('Search meals'));
    await tester.pumpAndSettle();

    expect(find.text('No meals found.'), findsOneWidget);
  });

  testWidgets('Search handles errors and retry', (tester) async {
    final api = FakeMealApi(includeSecondMeal: true);
    api.shouldFail = true;

    await tester.pumpWidget(MaterialApp(home: SearchScreen(api: api)));

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.tap(find.byTooltip('Search meals'));
    await tester.pumpAndSettle();

    expect(find.text('Failed to search meals.'), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.text('2 results for "Chicken"'), findsOneWidget);
  });

  testWidgets('Blank search does not call API', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: SearchScreen(api: api)));

    await tester.enterText(find.byType(TextField), '   ');

    await tester.tap(find.byTooltip('Search meals'));
    await tester.pumpAndSettle();

    expect(api.requestedQuery, isNull);

    expect(find.text('Enter a meal name to search.'), findsOneWidget);
  });
}
