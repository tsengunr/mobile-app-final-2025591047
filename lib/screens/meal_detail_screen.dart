import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealApi? api;

  const MealDetailScreen({super.key, required this.mealId, this.api});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  final FavoritesStorage _storage = FavoritesStorage();

  Meal? _meal;
  bool _isLoading = true;
  String? _error;

  bool? _isFavorite;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _isFavorite = null;
    });

    try {
      final meal = await _api.fetchMealDetails(widget.mealId);

      if (!mounted) {
        return;
      }

      setState(() {
        _meal = meal;
        _isLoading = false;
      });

      await _loadFavoriteStatus();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load recipe.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFavoriteStatus() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final isFavorite = await _storage.isFavorite(widget.mealId);

      if (!mounted) {
        return;
      }

      setState(() {
        _isFavorite = isFavorite;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isFavorite = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    final meal = _meal;

    if (meal == null || _isSaving) {
      return;
    }

    if (_isFavorite == null) {
      await _loadFavoriteStatus();
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final isFavorite = await _storage.toggleFavorite(meal);

      if (!mounted) {
        return;
      }

      setState(() {
        _isFavorite = isFavorite;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite ? 'Added to favorites' : 'Removed from favorites',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isFavorite = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update favorites.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        actions: [
          if (_meal != null && !_isLoading && _error == null)
            IconButton(
              tooltip: _isFavorite == null
                  ? 'Retry favorite status'
                  : _isFavorite!
                  ? 'Remove from favorites'
                  : 'Add to favorites',
              onPressed: _isSaving ? null : _toggleFavorite,
              icon: Icon(
                _isFavorite == null
                    ? Icons.sync
                    : _isFavorite!
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: _isFavorite == true ? Colors.red : null,
              ),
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
            ElevatedButton(onPressed: _loadMeal, child: const Text('Retry')),
          ],
        ),
      );
    }

    final meal = _meal;

    if (meal == null) {
      return const Center(child: Text('Recipe not found.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            height: 250,
            child: meal.imageUrl.isEmpty
                ? const Icon(Icons.restaurant, size: 64)
                : Image.network(
                    meal.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image, size: 64);
                    },
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            meal.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Category: ${meal.category ?? 'Unknown'}'),
          Text('Area: ${meal.area ?? 'Unknown'}'),
          const SizedBox(height: 16),
          const Divider(),
          const Text(
            'Ingredients',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (meal.ingredients.isEmpty) const Text('No ingredients available.'),
          for (final ingredient in meal.ingredients)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('• $ingredient'),
            ),
          const SizedBox(height: 16),
          const Divider(),
          const Text(
            'Instructions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            (meal.instructions ?? '').trim().isEmpty
                ? 'No instructions available.'
                : meal.instructions!,
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
        ],
      ),
    );
  }
}
