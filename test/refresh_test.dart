import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/screens/meal_list_screen.dart';

class FakeMealApi extends MealApi {
  int categoryRequests = 0;
  int mealRequests = 0;

  bool shouldFail = false;
  String? requestedCategory;

  Completer<List<Category>>? pendingCategories;

  @override
  Future<List<Category>> fetchCategories() async {
    categoryRequests++;

    if (shouldFail) {
      throw Exception('Network error');
    }

    final pending = pendingCategories;

    if (pending != null) {
      return pending.future;
    }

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
    mealRequests++;
    requestedCategory = category;

    if (shouldFail) {
      throw Exception('Network error');
    }

    return [
      Meal(
        id: '52772',
        name: mealRequests == 1
            ? 'Original Chicken Recipe'
            : 'Updated Chicken Recipe',
        imageUrl: '',
      ),
    ];
  }
}

void main() {
  testWidgets('Home refresh preserves content and updates categories', (
    tester,
  ) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    expect(api.categoryRequests, 1);
    expect(find.text('Chicken'), findsOneWidget);

    final pending = Completer<List<Category>>();
    api.pendingCategories = pending;

    final indicator = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );

    final refresh = indicator.show();

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(api.categoryRequests, 2);

    // Old categories remain visible during refresh.
    expect(find.text('Chicken'), findsOneWidget);

    pending.complete(const [
      Category(
        id: '2',
        name: 'Beef',
        imageUrl: '',
        description: 'Beef recipes',
      ),
    ]);

    await tester.pumpAndSettle();
    await refresh;

    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Chicken'), findsNothing);
  });

  testWidgets('Pulling down refreshes the category meal list', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(categoryName: 'Chicken', api: api),
      ),
    );

    await tester.pumpAndSettle();

    expect(api.mealRequests, 1);

    expect(find.text('Original Chicken Recipe'), findsOneWidget);

    await tester.dragFrom(
      tester.getTopLeft(find.byType(ListView)) + const Offset(40, 30),
      const Offset(0, 350),
    );

    await tester.pumpAndSettle();

    expect(api.mealRequests, 2);
    expect(api.requestedCategory, 'Chicken');

    expect(find.text('Updated Chicken Recipe'), findsOneWidget);

    expect(find.text('Original Chicken Recipe'), findsNothing);
  });

  testWidgets('Failed refresh displays error and supports retry', (
    tester,
  ) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    api.shouldFail = true;

    final indicator = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );

    // Start the refresh without waiting for its animation.
    unawaited(indicator.show());

    await tester.pumpAndSettle();

    expect(find.text('Failed to load categories.'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(api.categoryRequests, 3);
    expect(find.text('Chicken'), findsOneWidget);
  });
}
