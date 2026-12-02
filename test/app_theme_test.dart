import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chrome_plate/theme/app_theme.dart';

void main() {
  test('Light theme uses Chrome Plate light colors', () {
    final theme = AppTheme.light();

    expect(theme.brightness, Brightness.light);

    expect(theme.scaffoldBackgroundColor, AppTheme.lightBackground);

    expect(theme.colorScheme.primary, AppTheme.lightPrimary);

    expect(theme.colorScheme.surface, AppTheme.lightSurface);
  });

  test('Dark theme uses Chrome Plate dark colors', () {
    final theme = AppTheme.dark();

    expect(theme.brightness, Brightness.dark);

    expect(theme.scaffoldBackgroundColor, AppTheme.darkBackground);

    expect(theme.colorScheme.primary, AppTheme.chrome);

    expect(theme.colorScheme.surface, AppTheme.darkSurface);
  });

  test('Both themes share consistent typography and shapes', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(
      light.textTheme.titleLarge?.fontSize,
      dark.textTheme.titleLarge?.fontSize,
    );

    expect(
      light.textTheme.headlineMedium?.fontWeight,
      dark.textTheme.headlineMedium?.fontWeight,
    );

    expect(light.cardTheme.elevation, 0);
    expect(dark.cardTheme.elevation, 0);
  });
}
