import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/screens/area_screen.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';

class FakeMealApi extends MealApi {
  String? requestedArea;
  bool shouldFail = false;

  @override
  Future<List<Category>> fetchCategories() async {
    return const [];
  }

  @override
  Future<List<String>> fetchAreas() async {
    return ['Italian', 'Japanese'];
  }

  @override
  Future<List<Meal>> fetchMealsByArea(String area) async {
    requestedArea = area;

    if (shouldFail) {
      throw Exception('Network error');
    }

    if (area == 'Japanese') {
      return [];
    }

    return const [Meal(id: '52771', name: 'Spicy Arrabiata', imageUrl: '')];
  }

  @override
  Future<Meal> fetchMealDetails(String id) async {
    return const Meal(
      id: '52771',
      name: 'Spicy Arrabiata',
      imageUrl: '',
      category: 'Vegetarian',
      area: 'Italian',
      instructions: 'Cook the pasta.',
      ingredients: ['200 g Pasta'],
    );
  }
}

void main() {
  test('API parses unique and sorted areas', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['a'], 'list');

      return http.Response('''
        {
          "meals": [
            {"strArea": "Japanese"},
            {"strArea": "Italian"},
            {"strArea": "Italian"}
          ]
        }
        ''', 200);
    });

    final api = MealApi(client: client);

    expect(await api.fetchAreas(), ['Italian', 'Japanese']);
  });

  test('API filters meals by area', () async {
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/filter.php'));

      expect(request.url.queryParameters['a'], 'Italian');

      return http.Response('''
        {
          "meals": [
            {
              "idMeal": "52771",
              "strMeal": "Spicy Arrabiata",
              "strMealThumb": ""
            }
          ]
        }
        ''', 200);
    });

    final api = MealApi(client: client);
    final meals = await api.fetchMealsByArea('Italian');

    expect(meals.length, 1);
    expect(meals.first.name, 'Spicy Arrabiata');
  });

  testWidgets('Selecting an area displays its meals', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Explore cuisines'));

    await tester.pumpAndSettle();

    expect(find.byType(AreaScreen), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Italian').last);
    await tester.pumpAndSettle();

    expect(api.requestedArea, 'Italian');

    expect(find.text('Spicy Arrabiata'), findsOneWidget);

    await tester.tap(find.text('Spicy Arrabiata'));
    await tester.pumpAndSettle();

    expect(find.byType(MealDetailScreen), findsOneWidget);

    expect(find.text('Area: Italian'), findsOneWidget);
  });

  testWidgets('Area filter handles empty meal results', (tester) async {
    await tester.pumpWidget(MaterialApp(home: AreaScreen(api: FakeMealApi())));

    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<String>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Japanese').last);
    await tester.pumpAndSettle();

    expect(find.text('No meals found.'), findsOneWidget);
  });

  testWidgets('Area filter handles errors and retry', (tester) async {
    final api = FakeMealApi();
    api.shouldFail = true;

    await tester.pumpWidget(MaterialApp(home: AreaScreen(api: api)));

    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<String>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Italian').last);
    await tester.pumpAndSettle();

    expect(find.text('Failed to load meals.'), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Spicy Arrabiata'), findsOneWidget);
  });
}
