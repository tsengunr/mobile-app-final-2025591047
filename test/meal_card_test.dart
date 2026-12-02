import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/meal.dart';
import 'package:chrome_plate/theme/app_theme.dart';
import 'package:chrome_plate/widgets/meal_card.dart';
import 'package:chrome_plate/widgets/section_header.dart';

void main() {
  const meal = Meal(
    id: '52772',
    name: 'Teriyaki Chicken Casserole',
    imageUrl: '',
  );

  testWidgets('Meal card displays information and handles taps', (
    tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: MealCard(
            meal: meal,
            onTap: () {
              tapped = true;
            },
          ),
        ),
      ),
    );

    expect(find.text(meal.name), findsOneWidget);

    expect(find.text('View recipe'), findsOneWidget);

    expect(find.byIcon(Icons.restaurant), findsOneWidget);

    expect(find.byIcon(Icons.arrow_outward), findsOneWidget);

    await tester.tap(find.text(meal.name));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('Favorite meal card displays heart in dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: MealCard(meal: meal, isFavorite: true, onTap: () {}),
        ),
      ),
    );

    final heart = find.byIcon(Icons.favorite);

    expect(heart, findsOneWidget);

    expect(find.byIcon(Icons.arrow_outward), findsNothing);

    expect(tester.widget<Icon>(heart).color, AppTheme.darkFavorite);
  });

  testWidgets('Browsing components fit narrow mobile screens', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionHeader(
                label: 'THE RECIPE INDEX',
                title: 'Find your flavor.',
                subtitle: 'Discover recipes by their name.',
              ),

              const SizedBox(height: 24),

              MealCard(
                meal: const Meal(
                  id: '1',
                  name:
                      'An extremely long chicken '
                      'recipe name with many ingredients',
                  imageUrl: '',
                ),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SectionHeader), findsOneWidget);

    expect(find.byType(MealCard), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
