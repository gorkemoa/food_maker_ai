import 'package:flutter/material.dart';
import '../../models/recipe_model.dart';
import '../../services/constants.dart';
import '../../services/theme_service.dart';

class RecipeCard extends StatelessWidget {
  final RecipeModel recipe;
  final VoidCallback onTap;
  final bool showFavoriteIcon;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.showFavoriteIcon = false,
  });

  String get _categoryEmoji {
    // Prefer specific item emoji when available
    final key = recipe.itemType.isNotEmpty ? recipe.itemType : recipe.category;
    return AppConstants.emojiForItem(key);
  }

  Color _difficultyColor(String d) {
    switch (d) {
      case 'easy':
        return AppTheme.successGreen;
      case 'medium':
        return AppTheme.warningOrange;
      case 'hard':
        return AppTheme.errorRed;
      default:
        return AppTheme.primaryGold;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final border = isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final diffColor = _difficultyColor(recipe.difficulty);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          children: [
            // Emoji icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.primaryGold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(_categoryEmoji,
                    style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                      letterSpacing: -0.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _Badge(
                        label: recipe.difficulty,
                        color: diffColor,
                      ),
                      if (recipe.prepTime.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.access_time_rounded,
                            size: 12, color: textSecondary),
                        const SizedBox(width: 3),
                        Text(
                          recipe.prepTime,
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                      ],
                      if (recipe.liked == true) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.thumb_up_rounded,
                            size: 12, color: AppTheme.successGreen),
                      ] else if (recipe.liked == false) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.thumb_down_rounded,
                            size: 12, color: AppTheme.errorRed),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Right side
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (recipe.isFavorite || showFavoriteIcon)
                  Icon(
                    recipe.isFavorite
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                    color: recipe.isFavorite
                        ? AppTheme.primaryGold
                        : textSecondary,
                  ),
                const SizedBox(height: 4),
                Icon(Icons.chevron_right_rounded,
                    size: 18, color: textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
