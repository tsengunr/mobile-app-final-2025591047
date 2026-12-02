import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  bool shouldFail = false;

  @override
  Future<List<Category>> fetchCategories() async {
    if (shouldFail) {
      throw Exception('Network error');
    }

    return const [
      Category(
        id: '1',
        name: 'Beef',
        imageUrl: '',
        description: 'Beef recipes',
      ),
      Category(
        id: '2',
        name: 'Chicken',
        imageUrl: '',
        description: 'Chicken recipes',
      ),
    ];
  }
}

void main() {
  testWidgets('Home screen displays categories', (tester) async {
    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: FakeMealApi())));

    await tester.pumpAndSettle();

    expect(find.text('Chrome Plate'), findsOneWidget);
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Chicken'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('Home screen handles errors and retry', (tester) async {
    final api = FakeMealApi();
    api.shouldFail = true;

    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: api)));

    await tester.pumpAndSettle();

    expect(find.text('Failed to load categories.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    api.shouldFail = false;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
