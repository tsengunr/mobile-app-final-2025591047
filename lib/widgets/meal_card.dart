import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../theme/app_theme.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  final bool isFavorite;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _buildImage(context),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),

                    const SizedBox(height: 4),

                    Text('View recipe', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                isFavorite ? Icons.favorite : Icons.arrow_outward,
                size: 20,
                color: isFavorite
                    ? (isDark ? AppTheme.darkFavorite : AppTheme.lightFavorite)
                    : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: SizedBox(
        width: 76,
        height: 76,
        child: ColoredBox(
          color: colors.surfaceContainerHighest,
          child: meal.imageUrl.isEmpty
              ? _buildImageFallback(context, Icons.restaurant)
              : Image.network(
                  meal.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildImageFallback(
                      context,
                      Icons.broken_image_outlined,
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildImageFallback(BuildContext context, IconData icon) {
    return Center(
      child: Icon(
        icon,
        size: 28,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
