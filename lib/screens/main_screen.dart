import 'package:flutter/material.dart';

import '../services/meal_api.dart';

import 'home_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';

class MainScreen extends StatefulWidget {
  final MealApi? api;
  final bool isDarkMode;
  final Future<void> Function(bool)? onThemeChanged;

  const MainScreen({
    super.key,
    this.api,
    this.isDarkMode = false,
    this.onThemeChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          TickerMode(
            enabled: _selectedIndex == 0,
            child: HomeScreen(
              api: widget.api,
              isDarkMode: widget.isDarkMode,
              onThemeChanged: widget.onThemeChanged,
              isActive: _selectedIndex == 0,
            ),
          ),

          TickerMode(
            enabled: _selectedIndex == 1,
            child: SearchScreen(api: widget.api),
          ),

          TickerMode(
            enabled: _selectedIndex == 2,
            child: FavoritesScreen(
              api: widget.api,
              isActive: _selectedIndex == 2,
            ),
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          FocusScope.of(context).unfocus();

          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),

          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
