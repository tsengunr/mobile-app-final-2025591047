import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';

class FakeMealApi extends MealApi {
  final String? youtubeUrl;

  FakeMealApi({this.youtubeUrl});

  @override
  Future<Meal> fetchMealDetails(String id) async {
    return Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
      category: 'Chicken',
      area: 'Japanese',
      instructions: 'Cook the chicken.',
      ingredients: const ['200 g Chicken'],
      youtubeUrl: youtubeUrl,
    );
  }
}

void main() {
  testWidgets('Recipe displays and opens YouTube tutorial', (tester) async {
    const url = 'https://www.youtube.com/watch?v=abc123';

    Uri? openedUri;

    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52772',
          api: FakeMealApi(youtubeUrl: url),
          videoLauncher: (uri) async {
            openedUri = uri;
            return true;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Watch tutorial'), findsOneWidget);

    await tester.ensureVisible(find.text('Watch tutorial'));

    await tester.tap(find.text('Watch tutorial'));
    await tester.pumpAndSettle();

    expect(openedUri, Uri.parse(url));
  });

  testWidgets('Recipe without video hides tutorial card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(mealId: '52772', api: FakeMealApi()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Watch tutorial'), findsNothing);

    expect(find.text('Ingredients'), findsOneWidget);
  });

  testWidgets('Recipe with invalid URL hides tutorial card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52772',
          api: FakeMealApi(youtubeUrl: 'https://example.com'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Watch tutorial'), findsNothing);
  });

  testWidgets('Recipe supports shortened YouTube links', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52772',
          api: FakeMealApi(youtubeUrl: 'https://youtu.be/abc123'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Watch tutorial'), findsOneWidget);
  });

  testWidgets('Failed video launch displays error message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52772',
          api: FakeMealApi(
            youtubeUrl: 'https://www.youtube.com/watch?v=abc123',
          ),
          videoLauncher: (uri) async {
            return false;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Watch tutorial'));

    await tester.tap(find.text('Watch tutorial'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open YouTube video.'), findsOneWidget);

    expect(find.byType(MealDetailScreen), findsOneWidget);
  });
}
