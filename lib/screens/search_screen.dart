import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_state.dart';
import '../widgets/meal_card.dart';
import '../widgets/section_header.dart';

import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final MealApi? api;

  const SearchScreen({super.key, this.api});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  final TextEditingController _controller = TextEditingController();

  List<Meal> _meals = [];

  bool _isLoading = false;
  String? _error;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String input) async {
    if (_isLoading) {
      return;
    }

    final query = input.trim();

    if (query.length < 3) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _error = null;
      _lastQuery = query;
      _meals = [];
    });

    try {
      final meals = await _api.searchMeals(query);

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
        _error = 'Failed to search meals.';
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
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!keyboardVisible) ...[
                  const SectionHeader(
                    label: 'THE RECIPE INDEX',
                    title: 'Find your flavor.',
                    subtitle: 'Discover recipes by their name.',
                  ),

                  const SizedBox(height: AppTheme.spaceLg),
                ],

                _buildSearchField(),
              ],
            ),
          ),

          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _controller,
      enabled: !_isLoading,
      textInputAction: TextInputAction.search,
      onChanged: (input) {
        setState(() {
          if (input.trim().length < 3) {
            _meals = [];
            _error = null;
            _lastQuery = '';
          }
        });
      },
      onSubmitted: _search,
      decoration: InputDecoration(
        labelText: 'Meal name',
        hintText: 'Enter meal name',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Search meals',
          onPressed: _isLoading ? null : () => _search(_controller.text),
          icon: const Icon(Icons.arrow_forward),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_controller.text.trim().length < 3) {
      return _buildEmptyState(
        Icons.search,
        'Type at least 3 letters',
        'Your next favorite recipe is waiting.',
      );
    }

    if (_isLoading) {
      return const LoadingView();
    }

    if (_error != null) {
      return ErrorView(message: _error!, onRetry: () => _search(_lastQuery));
    }

    if (_lastQuery.isEmpty) {
      return _buildEmptyState(
        Icons.search,
        'Enter a meal name to search.',
        'Your next favorite recipe is waiting.',
      );
    }

    if (_meals.isEmpty) {
      return _buildEmptyState(
        Icons.search_off,
        'No meals found.',
        'Try searching for a different meal.',
      );
    }

    final count = _meals.length;

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),

      itemCount: count + 1,

      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '$count ${count == 1 ? 'result' : 'results'} for "$_lastQuery"',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }

        final meal = _meals[index - 1];

        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: theme.colorScheme.onSurfaceVariant),

            const SizedBox(height: 16),

            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),

            const SizedBox(height: 6),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
