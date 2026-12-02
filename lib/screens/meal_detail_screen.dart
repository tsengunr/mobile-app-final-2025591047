import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealApi? api;
  final Future<bool> Function(Uri)? videoLauncher;

  const MealDetailScreen({
    super.key,
    required this.mealId,
    this.api,
    this.videoLauncher,
  });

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

  bool _isOpeningVideo = false;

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

  // Validate the recipe's YouTube URL.
  Uri? _getYoutubeUri(String? url) {
    if (url == null || url.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(url.trim());

    if (uri == null || uri.scheme != 'https') {
      return null;
    }

    const youtubeHosts = {'youtube.com', 'www.youtube.com', 'm.youtube.com'};

    if (youtubeHosts.contains(uri.host)) {
      final videoId = uri.queryParameters['v'];

      if (uri.path == '/watch' &&
          videoId != null &&
          videoId.trim().isNotEmpty) {
        return uri;
      }
    }

    if (uri.host == 'youtu.be' &&
        uri.pathSegments.length == 1 &&
        uri.pathSegments.first.isNotEmpty) {
      return uri;
    }

    return null;
  }

  // Open the tutorial using an external application.
  Future<void> _openYoutube(Uri uri) async {
    if (_isOpeningVideo) {
      return;
    }

    setState(() {
      _isOpeningVideo = true;
    });

    try {
      final launcher = widget.videoLauncher;

      final success = launcher == null
          ? await launchUrl(uri, mode: LaunchMode.externalApplication)
          : await launcher(uri);

      if (!success) {
        throw Exception('Unable to open video');
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube video.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningVideo = false;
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

    final youtubeUri = _getYoutubeUri(meal.youtubeUrl);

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

          if (youtubeUri != null) ...[
            const SizedBox(height: 20),
            _buildYoutubeCard(youtubeUri),
          ],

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

  Widget _buildYoutubeCard(Uri uri) {
    return Material(
      color: const Color(0xFF202226),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _isOpeningVideo ? null : () => _openYoutube(uri),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF0033),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isOpeningVideo ? 'Opening video...' : 'Watch tutorial',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'Learn how to cook it on YouTube',
                      style: TextStyle(color: Color(0xFFBFC3CA), fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              if (_isOpeningVideo)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFBFC3CA),
                  ),
                )
              else
                const Icon(
                  Icons.open_in_new,
                  color: Color(0xFFBFC3CA),
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
