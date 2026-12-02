import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/theme/app_theme.dart';
import 'package:chrome_plate/widgets/category_card.dart';

class FakeMealApi extends MealApi {
  int requestCount = 0;

  @override
  Future<List<Category>> fetchCategories() async {
    requestCount++;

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
  testWidgets('Home displays redesigned content and responsive grid', (
    tester,
  ) async {
    final api = FakeMealApi();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: HomeScreen(api: api),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Find your next favorite.'), findsOneWidget);

    expect(find.text('Surprise me'), findsOneWidget);
    expect(find.text('2 collections'), findsOneWidget);
    expect(find.byType(CategoryCard), findsNWidgets(2));
    expect(find.byType(RefreshIndicator), findsOneWidget);

    int getColumnCount() {
      final grid = tester.widget<GridView>(find.byType(GridView));

      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

      return delegate.crossAxisCount;
    }

    // Mobile layout.
    expect(getColumnCount(), 2);

    // Tablet layout.
    tester.view.physicalSize = const Size(800, 800);
    await tester.pumpAndSettle();

    expect(getColumnCount(), 3);

    // Desktop layout.
    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpAndSettle();

    expect(getColumnCount(), 4);

    // Resizing must not trigger another API request.
    expect(api.requestCount, 1);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Category card displays its name and handles taps', (
    tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 144,
              child: CategoryCard(
                category: const Category(
                  id: '1',
                  name: 'Chicken',
                  imageUrl: '',
                  description: 'Chicken recipes',
                ),
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Chicken'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
    expect(find.byIcon(Icons.arrow_outward), findsOneWidget);

    await tester.tap(find.text('Chicken'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}
