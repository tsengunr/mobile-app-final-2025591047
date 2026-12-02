import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Spacing
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  // Border radius
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  // Brand colors
  static const Color chrome = Color(0xFFC5C8CE);
  static const Color charcoal = Color(0xFF202226);
  static const Color youtubeRed = Color(0xFFFF0033);

  // Light colors
  static const Color lightBackground = Color(0xFFF5F5F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFE8EAED);
  static const Color lightPrimary = Color(0xFF34383F);
  static const Color lightText = Color(0xFF17181B);
  static const Color lightMuted = Color(0xFF656A73);
  static const Color lightBorder = Color(0xFFDADDE2);
  static const Color lightFavorite = Color(0xFFDC2626);

  // Dark colors
  static const Color darkBackground = Color(0xFF111214);
  static const Color darkSurface = Color(0xFF1C1E22);
  static const Color darkElevated = Color(0xFF282B30);
  static const Color darkText = Color(0xFFF4F4F5);
  static const Color darkMuted = Color(0xFFA1A5AD);
  static const Color darkBorder = Color(0xFF34373D);
  static const Color darkFavorite = Color(0xFFEF4444);

  static ThemeData light() {
    return _buildTheme(Brightness.light);
  }

  static ThemeData dark() {
    return _buildTheme(Brightness.dark);
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background = isDark ? darkBackground : lightBackground;

    final surface = isDark ? darkSurface : lightSurface;

    final elevated = isDark ? darkElevated : lightElevated;

    final primary = isDark ? chrome : lightPrimary;

    final foreground = isDark ? darkText : lightText;

    final muted = isDark ? darkMuted : lightMuted;

    final border = isDark ? darkBorder : lightBorder;

    final onPrimary = isDark ? lightText : Colors.white;

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          primaryContainer: elevated,
          onPrimaryContainer: foreground,
          secondary: primary,
          onSecondary: onPrimary,
          secondaryContainer: elevated,
          onSecondaryContainer: foreground,
          surface: surface,
          onSurface: foreground,
          onSurfaceVariant: muted,
          surfaceContainerLowest: background,
          surfaceContainerLow: surface,
          surfaceContainer: surface,
          surfaceContainerHigh: elevated,
          surfaceContainerHighest: elevated,
          outline: muted,
          outlineVariant: border,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
    );

    final textTheme = base.textTheme.copyWith(
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        color: foreground,
      ),

      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: foreground,
      ),

      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: foreground,
      ),

      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: foreground,
      ),

      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),

      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: foreground),

      bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: foreground),

      bodySmall: TextStyle(fontSize: 12, height: 1.4, color: muted),

      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: muted,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,

      textTheme: textTheme,

      appBarTheme: AppBarThemeData(
        backgroundColor: background,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),

      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: border),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: elevated,
        elevation: 0,

        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final selected = states.contains(WidgetState.selected);

          return IconThemeData(color: selected ? foreground : muted, size: 24);
        }),

        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);

          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? foreground : muted,
          );
        }),
      ),

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surface,

        hintStyle: TextStyle(color: muted, fontSize: 14),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: border),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: muted),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
        ),
      ),

      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 24),

      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? darkElevated : charcoal,

        contentTextStyle: const TextStyle(color: Colors.white),

        actionTextColor: chrome,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
    );
  }
}
