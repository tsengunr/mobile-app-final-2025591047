import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/main.dart';
import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/screens/search_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';
import 'package:chrome_plate/services/theme_storage.dart';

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
  test('Theme preference can be saved and loaded', () async {
    final storage = ThemeStorage();

    expect(await storage.loadDarkMode(), isFalse);

    await storage.saveDarkMode(true);

    final newStorage = ThemeStorage();

    expect(await newStorage.loadDarkMode(), isTrue);

    await newStorage.saveDarkMode(false);

    expect(await storage.loadDarkMode(), isFalse);
  });

  testWidgets('Theme switch changes the application theme', (tester) async {
    final api = FakeMealApi();

    await tester.pumpWidget(ChromePlateApp(api: api));

    await tester.pumpAndSettle();

    final home = find.byType(HomeScreen);

    expect(Theme.of(tester.element(home)).brightness, Brightness.light);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(home)).brightness, Brightness.dark);

    expect(await ThemeStorage().loadDarkMode(), isTrue);

    // Changing the theme should not reload categories.
    expect(api.requestCount, 1);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Search'),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(SearchScreen))).brightness,
      Brightness.dark,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(home)).brightness, Brightness.light);

    expect(await ThemeStorage().loadDarkMode(), isFalse);

    expect(api.requestCount, 1);
  });

  testWidgets('Application restores saved theme', (tester) async {
    await tester.pumpWidget(ChromePlateApp(api: FakeMealApi()));

    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Remove the current application.
    await tester.pumpWidget(const SizedBox.shrink());

    // Read the saved theme as main() would.
    final savedTheme = await ThemeStorage().loadDarkMode();

    await tester.pumpWidget(
      ChromePlateApp(api: FakeMealApi(), initialDarkMode: savedTheme),
    );

    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.dark,
    );

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}
