import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/recipe_repository.dart';
import 'app_card.dart';
import 'app_image.dart';

/// Kartu resep 4:3 (design.md 6.20).
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.data,
    required this.onTap,
    this.width,
  });

  final RecipeWithMatch data;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final recipe = data.recipe;
    final card = AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: AppSizes.recipeImageAspect,
            child: Container(
              color: AppColors.background400,
              alignment: Alignment.center,
              child: AppImage(
                asset: recipe.image == null || recipe.image!.trim().isEmpty
                    ? null
                    : 'recipes/${recipe.image}',
                width: double.infinity,
                height: double.infinity,
                placeholder: const AppImagePlaceholder(
                  emoji: '🍽️',
                  size: AppSizes.touch,
                  semanticLabel: 'Resep',
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.paragraph2SemiBold,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.menu_book_outlined,
                      size: AppSizes.nutrition,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        '${data.match.available} Bahan Tersedia',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label1Secondary,
                      ),
                    ),
                  ],
                ),
                if (recipe.cookTimeMinutes != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule,
                        size: AppSizes.nutrition,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${recipe.cookTimeMinutes} mnt',
                        style: AppTextStyles.label1Secondary,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return width == null ? card : SizedBox(width: width, child: card);
  }
}
