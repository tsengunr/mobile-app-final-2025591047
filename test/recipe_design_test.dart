import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/screens/meal_detail_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/theme/app_theme.dart';

class FakeMealApi extends MealApi {
  final bool hasIngredients;

  FakeMealApi({this.hasIngredients = true});

  @override
  Future<Meal> fetchMealDetails(String id) async {
    return Meal(
      id: id,
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
      category: 'Chicken',
      area: 'Japanese',
      instructions: 'Cook the chicken.',
      ingredients: hasIngredients
          ? const ['200 g Chicken', '2 tbsp Soy Sauce']
          : const [],
    );
  }
}

void main() {
  testWidgets('Ingredient checklist updates preparation progress', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MealDetailScreen(mealId: '52772', api: FakeMealApi()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('0/2 ready'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNWidgets(2));

    final ingredient = find.text('200 g Chicken');

    await tester.ensureVisible(ingredient);
    await tester.pumpAndSettle();

    await tester.tap(ingredient);
    await tester.pumpAndSettle();

    expect(find.text('1/2 ready'), findsOneWidget);

    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );

    expect(progress.value, 0.5);

    final secondIngredient = find.text('2 tbsp Soy Sauce');

    await tester.ensureVisible(secondIngredient);
    await tester.pumpAndSettle();

    await tester.tap(secondIngredient);
    await tester.pumpAndSettle();

    expect(find.text('2/2 ready'), findsOneWidget);

    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      1.0,
    );

    await tester.ensureVisible(ingredient);
    await tester.pumpAndSettle();

    await tester.tap(ingredient);
    await tester.pumpAndSettle();

    expect(find.text('1/2 ready'), findsOneWidget);
  });

  testWidgets('Recipe without ingredients displays a safe empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: MealDetailScreen(
          mealId: '52772',
          api: FakeMealApi(hasIngredients: false),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No ingredients available.'), findsOneWidget);

    expect(find.byType(LinearProgressIndicator), findsNothing);

    expect(find.byType(CheckboxListTile), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Recipe details fit a narrow mobile screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: MealDetailScreen(mealId: '52772', api: FakeMealApi()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

    expect(find.text('Category: Chicken'), findsOneWidget);

    expect(find.text('Area: Japanese'), findsOneWidget);

    await tester.ensureVisible(find.text('Instructions'));

    await tester.pumpAndSettle();

    expect(find.text('Cook the chicken.'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
