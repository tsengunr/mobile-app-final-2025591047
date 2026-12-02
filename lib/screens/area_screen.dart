import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_card.dart';
import '../widgets/section_header.dart';

import 'meal_detail_screen.dart';

class AreaScreen extends StatefulWidget {
  final MealApi? api;

  const AreaScreen({super.key, this.api});

  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  List<String> _areas = [];
  List<Meal> _meals = [];

  String? _selectedArea;

  bool _isLoadingAreas = true;
  bool _isLoadingMeals = false;

  String? _areasError;
  String? _mealsError;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() {
      _isLoadingAreas = true;
      _areasError = null;
    });

    try {
      final areas = await _api.fetchAreas();

      if (!mounted) {
        return;
      }

      setState(() {
        _areas = areas;
        _isLoadingAreas = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _areasError = 'Failed to load cuisines.';
        _isLoadingAreas = false;
      });
    }
  }

  Future<void> _loadMeals(String area) async {
    if (_isLoadingMeals) {
      return;
    }

    setState(() {
      _selectedArea = area;
      _isLoadingMeals = true;
      _mealsError = null;
      _meals = [];
    });

    try {
      final meals = await _api.fetchMealsByArea(area);

      if (!mounted) {
        return;
      }

      setState(() {
        _meals = meals;
        _isLoadingMeals = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _mealsError = 'Failed to load meals.';
        _isLoadingMeals = false;
      });
    }
  }

  void _openMeal(Meal meal) {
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
      appBar: AppBar(title: const Text('Explore cuisines')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoadingAreas) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_areasError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_areasError!),

            const SizedBox(height: 12),

            ElevatedButton(onPressed: _loadAreas, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_areas.isEmpty) {
      return const Center(child: Text('No cuisines available.'));
    }

    final resultsState = _buildResultsState();

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spaceMd),

      itemCount: resultsState != null ? 2 : _meals.length + 1,

      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildHeader();
        }

        if (resultsState != null) {
          return resultsState;
        }

        final meal = _meals[index - 1];

        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }

  Widget _buildHeader() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          label: 'THE WORLD ON A PLATE',
          title: 'A world of flavors.',
          subtitle: 'Explore recipes by their origin.',
        ),

        const SizedBox(height: AppTheme.spaceLg),

        Text('Select an area', style: textTheme.titleMedium),

        const SizedBox(height: AppTheme.spaceSm),

        _buildDropdown(),

        const SizedBox(height: AppTheme.spaceLg),

        if (_meals.isNotEmpty && !_isLoadingMeals && _mealsError == null) ...[
          Text('${_meals.length} meals found', style: textTheme.bodySmall),

          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildDropdown() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.public, color: colors.onSurfaceVariant),

          const SizedBox(width: 12),

          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedArea,
                hint: const Text('Choose a cuisine'),
                isExpanded: true,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),

                items: _areas.map((area) {
                  return DropdownMenuItem<String>(
                    value: area,
                    child: Text(area, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),

                onChanged: _isLoadingMeals
                    ? null
                    : (area) {
                        if (area != null) {
                          _loadMeals(area);
                        }
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildResultsState() {
    if (_isLoadingMeals) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_mealsError != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(_mealsError!),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: () {
                _loadMeals(_selectedArea!);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_selectedArea == null) {
      return _buildEmptyState(
        Icons.public,
        'Choose a cuisine to explore meals.',
      );
    }

    if (_meals.isEmpty) {
      return _buildEmptyState(Icons.restaurant_menu, 'No meals found.');
    }

    // Returning null means recipes are available.
    return null;
  }

  Widget _buildEmptyState(IconData icon, String message) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 52, color: theme.colorScheme.onSurfaceVariant),

          const SizedBox(height: 16),

          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
