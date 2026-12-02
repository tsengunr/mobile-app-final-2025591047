import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:chrome_plate/services/meal_api.dart';

void main() {
  test('API parses categories correctly', () async {
    final client = MockClient((request) async {
      return http.Response('''
        {
          "categories": [
            {
              "idCategory": "1",
              "strCategory": "Chicken",
              "strCategoryThumb": "",
              "strCategoryDescription": "Chicken recipes"
            }
          ]
        }
        ''', 200);
    });

    final api = MealApi(client: client);
    final categories = await api.fetchCategories();

    expect(categories.length, 1);
    expect(categories.first.name, 'Chicken');
  });

  test('API handles null search results', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['s'], 'Chicken Soup');

      return http.Response('{"meals": null}', 200);
    });

    final api = MealApi(client: client);
    final meals = await api.searchMeals('Chicken Soup');

    expect(meals, isEmpty);
  });

  test('API handles server errors', () async {
    final client = MockClient((request) async {
      return http.Response('Server error', 500);
    });

    final api = MealApi(client: client);

    await expectLater(api.fetchCategories(), throwsException);
  });

  test('API rejects invalid JSON', () async {
    final client = MockClient((request) async {
      return http.Response('Not valid JSON', 200);
    });

    final api = MealApi(client: client);

    await expectLater(api.fetchCategories(), throwsFormatException);
  });

  test('API rejects missing meals field', () async {
    final client = MockClient((request) async {
      return http.Response('{}', 200);
    });

    final api = MealApi(client: client);

    await expectLater(api.searchMeals('Chicken'), throwsFormatException);
  });

  test('API handles missing recipe details', () async {
    final client = MockClient((request) async {
      return http.Response('{"meals": null}', 200);
    });

    final api = MealApi(client: client);

    await expectLater(api.fetchMealDetails('12345'), throwsException);
  });
}
