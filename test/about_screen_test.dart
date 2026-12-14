import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/screens/about_screen.dart';
import 'package:chrome_plate/screens/home_screen.dart';
import 'package:chrome_plate/services/meal_api.dart';

class FakeMealApi extends MealApi {
  @override
  Future<List<Category>> fetchCategories() async {
    return const [];
  }
}

void main() {
  testWidgets('About screen displays developer information', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    await tester.pumpAndSettle();

    expect(find.text('About'), findsOneWidget);
    expect(find.text('Chrome\nPlate.'), findsOneWidget);
    expect(find.text(AboutScreen.studentName), findsOneWidget);

    expect(find.text('Student ID: ${AboutScreen.studentId}'), findsOneWidget);
    expect(find.text('YOUR NAME'), findsNothing);
    expect(find.text('Student ID: YOUR STUDENT ID'), findsNothing);

    expect(find.text('Kyungsung University'), findsOneWidget);
    expect(find.text('Flutter & Dart'), findsOneWidget);
    expect(find.text('TheMealDB API'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsNothing);
  });

  testWidgets('Home screen opens About screen', (tester) async {
    await tester.pumpWidget(MaterialApp(home: HomeScreen(api: FakeMealApi())));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
