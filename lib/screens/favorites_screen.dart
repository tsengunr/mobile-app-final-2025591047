import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_card.dart';
import '../widgets/section_header.dart';

import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final MealApi? api;
  final bool isActive;

  const FavoritesScreen({super.key, this.api, this.isActive = true});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();

  List<Meal> _favorites = [];

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadFavorites();
    }
  }

  @override
  void didUpdateWidget(covariant FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _loadFavorites();
    }
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final favorites = await _storage.loadFavorites();

      if (!mounted) {
        return;
      }

      setState(() {
        _favorites = favorites;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load favorites.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openMeal(Meal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MealDetailScreen(mealId: meal.id, api: widget.api),
      ),
    );

    if (!mounted) {
      return;
    }

    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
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
              onPressed: _loadFavorites,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spaceMd),

      itemCount: _favorites.isEmpty ? 2 : _favorites.length + 1,

      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spaceLg),
            child: SectionHeader(
              label: 'YOUR PERSONAL COLLECTION',
              title: 'Saved for later.',
              subtitle: '${_favorites.length} saved recipes',
            ),
          );
        }

        if (_favorites.isEmpty) {
          return _buildEmptyState();
        }

        final meal = _favorites[index - 1];

        return MealCard(
          meal: meal,
          isFavorite: true,
          onTap: () => _openMeal(meal),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.favorite_border,
            size: 56,
            color: theme.colorScheme.onSurfaceVariant,
          ),

          const SizedBox(height: 16),

          Text(
            'No favorites yet.',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Text(
            'Tap the heart on any recipe to add it '
            'to your personal collection.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
