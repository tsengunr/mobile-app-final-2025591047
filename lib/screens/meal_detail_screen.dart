import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import '../theme/app_theme.dart';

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

  final Set<int> _checkedIngredients = {};

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  // Load the complete recipe.
  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _isFavorite = null;
      _checkedIngredients.clear();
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

  // Retrieve the saved favorite status.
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

  // Add or remove the current recipe from favorites.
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

  // Validate YouTube video links.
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

  // Open YouTube externally.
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

  // Update the ingredient preparation checklist.
  void _toggleIngredient(int index, bool checked) {
    setState(() {
      if (checked) {
        _checkedIngredients.add(index);
      } else {
        _checkedIngredients.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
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
              color: _isFavorite == true
                  ? (isDark ? AppTheme.darkFavorite : AppTheme.lightFavorite)
                  : null,
            ),
          ),
        const SizedBox(width: AppTheme.spaceSm),
      ],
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
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spaceMd,
        AppTheme.spaceSm,
        AppTheme.spaceMd,
        AppTheme.spaceXl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRecipeImage(meal),

              const SizedBox(height: AppTheme.spaceLg),

              _buildRecipeHeader(meal),

              if (youtubeUri != null) ...[
                const SizedBox(height: AppTheme.spaceLg),
                _buildYoutubeCard(youtubeUri),
              ],

              const SizedBox(height: AppTheme.spaceMd),
              const Divider(),
              const SizedBox(height: AppTheme.spaceSm),

              _buildIngredients(meal),

              const SizedBox(height: AppTheme.spaceMd),
              const Divider(),
              const SizedBox(height: AppTheme.spaceSm),

              _buildInstructions(meal),

              const SizedBox(height: AppTheme.spaceXl),

              Center(
                child: Text(
                  'RECIPE DATA PROVIDED BY THEMEALDB',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Responsive recipe photography.
  Widget _buildRecipeImage(Meal meal) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = (constraints.maxWidth * 0.75)
            .clamp(220.0, 340.0)
            .toDouble();

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: meal.imageUrl.isEmpty
                  ? _buildImageFallback(Icons.restaurant)
                  : Image.network(
                      meal.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildImageFallback(Icons.broken_image_outlined);
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageFallback(IconData icon) {
    return Center(
      child: Icon(
        icon,
        size: 64,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  // Recipe name and metadata.
  Widget _buildRecipeHeader(Meal meal) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('THE RECIPE COLLECTION', style: textTheme.labelSmall),

        const SizedBox(height: AppTheme.spaceSm),

        Text(meal.name, style: textTheme.headlineMedium),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildMetadataChip(
              Icons.restaurant_menu,
              'Category: ${meal.category ?? 'Unknown'}',
            ),

            _buildMetadataChip(Icons.public, 'Area: ${meal.area ?? 'Unknown'}'),
          ],
        ),
      ],
    );
  }

  Widget _buildMetadataChip(IconData icon, String label) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }

  // Interactive ingredient preparation section.
  Widget _buildIngredients(Meal meal) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final total = meal.ingredients.length;
    final prepared = _checkedIngredients.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('01 / PREPARATION', style: theme.textTheme.labelSmall),

        const SizedBox(height: AppTheme.spaceSm),

        Row(
          children: [
            Expanded(
              child: Text('Ingredients', style: theme.textTheme.titleLarge),
            ),

            if (total > 0)
              Text('$prepared/$total ready', style: theme.textTheme.bodySmall),
          ],
        ),

        const SizedBox(height: 12),

        if (total == 0)
          Text('No ingredients available.', style: theme.textTheme.bodySmall)
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: prepared / total,
              minHeight: 4,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int index = 0; index < total; index++) ...[
                  _buildIngredientItem(index, meal.ingredients[index]),

                  if (index < total - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIngredientItem(int index, String ingredient) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final checked = _checkedIngredients.contains(index);

    return CheckboxListTile(
      value: checked,
      onChanged: (value) {
        _toggleIngredient(index, value ?? false);
      },
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: colors.primary,
      checkColor: colors.onPrimary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      title: Text(
        ingredient,
        style: theme.textTheme.bodyMedium?.copyWith(
          decoration: checked
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color: checked ? colors.onSurfaceVariant : colors.onSurface,
        ),
      ),
    );
  }

  // Cooking instructions.
  Widget _buildInstructions(Meal meal) {
    final textTheme = Theme.of(context).textTheme;

    final instructions = (meal.instructions ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('02 / COOKING', style: textTheme.labelSmall),

        const SizedBox(height: AppTheme.spaceSm),

        Text('Instructions', style: textTheme.titleLarge),

        const SizedBox(height: 12),

        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                instructions.isEmpty
                    ? 'No instructions available.'
                    : instructions,
                style: textTheme.bodyLarge?.copyWith(height: 1.7),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // External YouTube tutorial card.
  Widget _buildYoutubeCard(Uri uri) {
    return Material(
      color: AppTheme.charcoal,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _isOpeningVideo ? null : () => _openYoutube(uri),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.youtubeRed,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 28,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isOpeningVideo ? 'Opening video...' : 'Watch tutorial',
                      style: const TextStyle(
                        color: AppTheme.darkText,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'Follow along on YouTube',
                      style: TextStyle(color: AppTheme.chrome, fontSize: 12),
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
                    color: AppTheme.chrome,
                    strokeWidth: 2,
                  ),
                )
              else
                const Icon(
                  Icons.arrow_outward,
                  color: AppTheme.chrome,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
