import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/screens/main_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  int requestCount = 0;

  @override
  Future<List<Category>> fetchCategories() async {
    requestCount++;

    return const [
      Category(
        id: '1',
        name: 'Chicken',
        imageUrl: '',
        description: 'Chicken recipes',
      ),
    ];
  }
}

void main() {
  testWidgets('Bottom navigation switches screens', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(MaterialApp(home: MainScreen(api: api)));

    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Chicken'), findsOneWidget);
    expect(find.text('1 collection'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Search'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Enter a meal name to search.'), findsOneWidget);

    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Favorites'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No favorites yet.'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Chicken'), findsOneWidget);
    expect(api.requestCount, 1);
  });
}
