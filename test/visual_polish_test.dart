import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/screens/about_screen.dart';
import 'package:chrome_plate/theme/app_theme.dart';
import 'package:chrome_plate/widgets/screen_state.dart';

void main() {
  testWidgets('Shared loading view displays progress and message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: LoadingView(message: 'Loading recipes...')),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    expect(find.text('Loading recipes...'), findsOneWidget);
  });

  testWidgets('Shared error view displays message and calls retry', (
    tester,
  ) async {
    int retryCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ErrorView(
            message: 'Failed to load recipes.',
            onRetry: () {
              retryCount++;
            },
          ),
        ),
      ),
    );

    expect(find.text('Failed to load recipes.'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(retryCount, 1);

    expect(tester.takeException(), isNull);
  });

  testWidgets('About screen fits a narrow mobile display', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark(), home: const AboutScreen()),
    );

    await tester.pumpAndSettle();

    expect(find.text(AboutScreen.studentName), findsOneWidget);

    expect(find.text('Student ID: ${AboutScreen.studentId}'), findsOneWidget);

    expect(find.byType(Image), findsOneWidget);

    await tester.ensureVisible(find.text('TheMealDB API'));

    await tester.pumpAndSettle();

    expect(find.text('Flutter & Dart'), findsOneWidget);

    expect(find.text('TheMealDB API'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
