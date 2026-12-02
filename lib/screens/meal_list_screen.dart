import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_card.dart';
import '../widgets/section_header.dart';

import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String categoryName;
  final MealApi? api;

  const MealListScreen({super.key, required this.categoryName, this.api});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals({bool refresh = false}) async {
    setState(() {
      _isLoading = !refresh;
      _error = null;
    });

    try {
      final meals = await _api.fetchMealsByCategory(widget.categoryName);

      if (!mounted) {
        return;
      }

      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load meals.';
        _isLoading = false;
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
      appBar: AppBar(title: Text(widget.categoryName)),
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

            ElevatedButton(onPressed: _loadMeals, child: const Text('Retry')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadMeals(refresh: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTheme.spaceMd),

        itemCount: _meals.isEmpty ? 2 : _meals.length + 1,

        itemBuilder: (context, index) {
          // The first item is the editorial heading.
          if (index == 0) {
            return _buildHeader();
          }

          if (_meals.isEmpty) {
            return const SizedBox(
              height: 160,
              child: Center(child: Text('No meals found.')),
            );
          }

          final meal = _meals[index - 1];

          return MealCard(meal: meal, onTap: () => _openMeal(meal));
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceLg),
      child: SectionHeader(
        label:
            'THE COLLECTION / '
            '${widget.categoryName.toUpperCase()}',
        title: '${widget.categoryName} recipes.',
        subtitle: '${_meals.length} recipes found',
      ),
    );
  }
}
