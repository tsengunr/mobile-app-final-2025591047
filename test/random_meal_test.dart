import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  bool shouldFail = false;
  String? requestedId;
  int randomRequests = 0;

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
  Future<Meal> fetchRandomMeal() async {
    randomRequests++;

    if (shouldFail) {
      throw Exception('Network error');
    }

    return const Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
    );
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
  test('Random meal API parses response', () async {
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/random.php'));

      return http.Response('''
        {
          "meals": [
            {
              "idMeal": "52772",
              "strMeal": "Teriyaki Chicken Casserole",
              "strMealThumb": ""
            }
          ]
        }
        ''', 200);
    });

    final api = MealApi(client: client);
    final meal = await api.fetchRandomMeal();

    expect(meal.id, '52772');
    expect(meal.name, 'Teriyaki Chicken Casserole');
  });

  test('Random meal API handles empty response', () async {
    final client = MockClient((request) async {
      return http.Response('{"meals": null}', 200);
    });

    final api = MealApi(client: client);

    await expectLater(api.fetchRandomMeal(), throwsException);
  });

  testWidgets('Random meal opens recipe details', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Surprise me'));
    await tester.pumpAndSettle();

    expect(api.randomRequests, 1);
    expect(api.requestedId, '52772');

    expect(find.byType(MealDetailScreen), findsOneWidget);

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
  });

  testWidgets('Random meal handles errors and retry', (tester) async {
    final api = FakeMealApi();
    api.shouldFail = true;

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Surprise me'));
    await tester.pumpAndSettle();

    expect(find.text('Failed to load a random meal.'), findsOneWidget);

    expect(find.byType(HomeScreen), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(api.randomRequests, 2);

    expect(find.byType(MealDetailScreen), findsOneWidget);
  });
}
