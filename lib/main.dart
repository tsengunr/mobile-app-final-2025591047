import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'services/meal_api.dart';
import 'services/theme_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = ThemeStorage();

  bool isDarkMode = false;

  try {
    isDarkMode = await storage.loadDarkMode();
  } catch (error) {
    debugPrint('Failed to load theme preference: $error');
  }

  runApp(ChromePlateApp(initialDarkMode: isDarkMode));
}

class ChromePlateApp extends StatefulWidget {
  final bool initialDarkMode;
  final MealApi? api;

  const ChromePlateApp({super.key, this.initialDarkMode = false, this.api});

  @override
  State<ChromePlateApp> createState() => _ChromePlateAppState();
}

class _ChromePlateAppState extends State<ChromePlateApp> {
  final ThemeStorage _storage = ThemeStorage();

  late bool _isDarkMode = widget.initialDarkMode;

  bool _isSavingTheme = false;

  Future<void> _changeTheme(bool value) async {
    if (_isSavingTheme || value == _isDarkMode) {
      return;
    }

    setState(() {
      _isSavingTheme = true;
    });

    try {
      await _storage.saveDarkMode(value);

      if (!mounted) {
        return;
      }

      setState(() {
        _isDarkMode = value;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSavingTheme = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chrome Plate',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF68727D),
          brightness: Brightness.light,
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFBFC3CA),
          brightness: Brightness.dark,
        ),
      ),

      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: MainScreen(
        api: widget.api,
        isDarkMode: _isDarkMode,
        onThemeChanged: _isSavingTheme ? null : _changeTheme,
      ),
    );
  }
}
