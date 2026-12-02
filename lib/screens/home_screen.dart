import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_list_screen.dart';
import 'meal_detail_screen.dart';
import 'about_screen.dart';
import 'area_screen.dart';

class HomeScreen extends StatefulWidget {
  final MealApi? api;
  final bool isDarkMode;
  final Future<void> Function(bool)? onThemeChanged;

  const HomeScreen({
    super.key,
    this.api,
    this.isDarkMode = false,
    this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _error;

  bool _isRandomLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories({bool refresh = false}) async {
    setState(() {
      _isLoading = !refresh;
      _error = null;
    });

    try {
      final categories = await _api.fetchCategories();

      if (!mounted) {
        return;
      }

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load categories.';
        _isLoading = false;
      });
    }
  }

  Future<void> _changeTheme(bool value) async {
    final callback = widget.onThemeChanged;

    if (callback == null) {
      return;
    }

    try {
      await callback(value);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save theme preference.')),
      );
    }
  }

  Future<void> _openRandomMeal() async {
    if (_isRandomLoading) {
      return;
    }

    setState(() {
      _isRandomLoading = true;
    });

    final Meal meal;

    try {
      meal = await _api.fetchRandomMeal();
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to load a random meal.'),
          action: SnackBarAction(label: 'Retry', onPressed: _openRandomMeal),
        ),
      );

      return;
    } finally {
      if (mounted) {
        setState(() {
          _isRandomLoading = false;
        });
      }
    }

    if (!mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(mealId: meal.id, api: _api),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chrome Plate'),
        actions: [
          Tooltip(
            message: 'Dark mode',
            child: Switch(
              value: widget.isDarkMode,
              onChanged: widget.onThemeChanged == null ? null : _changeTheme,
              thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Icon(Icons.dark_mode, size: 16);
                }

                return const Icon(Icons.light_mode, size: 16);
              }),
            ),
          ),
          IconButton(
            tooltip: 'Explore cuisines',
            icon: const Icon(Icons.public),
            onPressed: _isRandomLoading
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AreaScreen(api: _api),
                      ),
                    );
                  },
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadCategories,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadCategories(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          if (_categories.isEmpty)
            const SizedBox(
              height: 160,
              child: Center(child: Text('No categories found.')),
            )
          else ...[
            _buildRandomMealCard(),

            const SizedBox(height: 20),

            const Text(
              'Categories',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _buildCategoryGrid(),
          ],
        ],
      ),
    );
  }

  Widget _buildRandomMealCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF202226),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DISCOVER SOMETHING NEW',
            style: TextStyle(
              color: Color(0xFFBFC3CA),
              fontSize: 10,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Not sure what to cook?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Let chance choose your next meal.',
            style: TextStyle(color: Color(0xFFBFC3CA)),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isRandomLoading ? null : _openRandomMeal,

              icon: _isRandomLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.shuffle),

              label: Text(_isRandomLoading ? 'Discovering...' : 'Surprise me'),

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE4E5E8),
                foregroundColor: const Color(0xFF202226),
                disabledForegroundColor: Colors.white70,
                disabledBackgroundColor: Colors.white24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _categories.length,

      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 150,
      ),

      itemBuilder: (context, index) {
        final category = _categories[index];

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MealListScreen(categoryName: category.name, api: _api),
                ),
              );
            },

            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(
                    child: category.imageUrl.isEmpty
                        ? const Icon(Icons.restaurant)
                        : Image.network(
                            category.imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.broken_image);
                            },
                          ),
                  ),

                  const SizedBox(height: 8),

                  Text(category.name, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
