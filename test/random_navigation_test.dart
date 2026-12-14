import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/main.dart';
import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/about_screen.dart';
import 'package:chrome_plate/screens/area_screen.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';
import 'package:chrome_plate/screens/meal_list_screen.dart';
import 'package:chrome_plate/screens/search_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

const oldMeal = Meal(id: '1', name: 'Old random recipe', imageUrl: '');

const newMeal = Meal(id: '2', name: 'New random recipe', imageUrl: '');

class FakeMealApi extends MealApi {
  final List<Completer<Meal>> requests = [];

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
  Future<Meal> fetchRandomMeal() {
    final completer = Completer<Meal>();

    requests.add(completer);

    return completer.future;
  }

  @override
  Future<Meal> fetchMealDetails(String id) async {
    return [oldMeal, newMeal].singleWhere((meal) => meal.id == id);
  }

  @override
  Future<List<Meal>> fetchMealsByCategory(String category) async => [newMeal];

  @override
  Future<List<String>> fetchAreas() async => ['Italian'];
}

Finder tab(String label) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
}

Future<void> tapRandom(WidgetTester tester) async {
  await tester.tap(find.text('Surprise me'));
  await tester.pump();
}

Finder homeDestination(Type screen) {
  if (screen == MealListScreen) {
    return find.text('Chicken');
  }

  return find.byTooltip(screen == AboutScreen ? 'About' : 'Explore cuisines');
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(tab(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Old random request cannot interfere with a newer request', (
    tester,
  ) async {
    final api = FakeMealApi();

    await tester.pumpWidget(ChromePlateApp(api: api));

    await tester.pumpAndSettle();

    // Start the first random request.
    await tester.tap(find.text('Surprise me'));
    await tester.pump();

    expect(api.requests.length, 1);

    // Leave Home, then return.
    await openTab(tester, 'Search');
    await openTab(tester, 'Home');

    expect(find.text('Surprise me'), findsOneWidget);

    // Start another random request.
    await tester.tap(find.text('Surprise me'));
    await tester.pump();

    expect(api.requests.length, 2);

    // Complete the outdated request first.
    api.requests[0].complete(oldMeal);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(MealDetailScreen), findsNothing);

    // The newer request is still loading.
    expect(find.text('Discovering...'), findsOneWidget);

    // Complete the current request.
    api.requests[1].complete(newMeal);

    await tester.pumpAndSettle();

    expect(find.byType(MealDetailScreen), findsOneWidget);

    expect(find.text(newMeal.name), findsOneWidget);

    expect(find.text(oldMeal.name), findsNothing);
  });

  for (final screen in [AboutScreen, MealListScreen, AreaScreen]) {
    testWidgets('Opening $screen invalidates a pending random request', (
      tester,
    ) async {
      final api = FakeMealApi();

      await tester.pumpWidget(ChromePlateApp(api: api));
      await tester.pumpAndSettle();

      await tapRandom(tester);
      expect(api.requests.length, 1);

      await tester.tap(homeDestination(screen));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);

      // Return before the response arrives so Home is visible again.
      await tester.pageBack();
      await tester.pumpAndSettle();

      api.requests.single.complete(oldMeal);
      await tester.pumpAndSettle();

      expect(find.byType(MealDetailScreen), findsNothing);
      expect(find.text('Surprise me'), findsOneWidget);
    });
  }

  testWidgets('Tab selection wins when the response arrives before rebuild', (
    tester,
  ) async {
    final api = FakeMealApi();
    await tester.pumpWidget(ChromePlateApp(api: api));
    await tester.pumpAndSettle();
    await tapRandom(tester);

    await tester.tap(tab('Search'));
    api.requests.single.complete(oldMeal);
    await tester.pumpAndSettle();

    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.byType(MealDetailScreen), findsNothing);
  });

  testWidgets('An outdated failure leaves the newer random request loading', (
    tester,
  ) async {
    final api = FakeMealApi();
    await tester.pumpWidget(ChromePlateApp(api: api));
    await tester.pumpAndSettle();
    await tapRandom(tester);
    await openTab(tester, 'Favorites');
    await openTab(tester, 'Home');
    await tapRandom(tester);

    api.requests.first.completeError(Exception('Network error'));
    await tester.pump();

    expect(find.text('Failed to load a random meal.'), findsNothing);
    expect(find.text('Discovering...'), findsOneWidget);

    api.requests.last.complete(newMeal);
    await tester.pumpAndSettle();
    expect(find.text(newMeal.name), findsOneWidget);
  });

  testWidgets('Rapid taps start one request and open one recipe route', (
    tester,
  ) async {
    final api = FakeMealApi();
    await tester.pumpWidget(ChromePlateApp(api: api));
    await tester.pumpAndSettle();

    final button = find.text('Surprise me');
    await tester.tap(button);
    await tester.tap(button);
    expect(api.requests.length, 1);

    api.requests.single.complete(newMeal);
    await tester.pumpAndSettle();
    expect(find.text(newMeal.name), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Surprise me'), findsOneWidget);
    expect(find.byType(MealDetailScreen), findsNothing);
  });

  testWidgets('Pending random requests are safe after Home is disposed', (
    tester,
  ) async {
    final api = FakeMealApi();
    await tester.pumpWidget(ChromePlateApp(api: api));
    await tester.pumpAndSettle();
    await tapRandom(tester);
    await tester.pumpWidget(const SizedBox.shrink());

    api.requests.single.completeError(Exception('Network error'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
