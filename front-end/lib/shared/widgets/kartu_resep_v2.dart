import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/recipe_repository.dart';
import 'app_image.dart';

/// Kartu resep untuk S3 (design.md 13.7) dan S6 (13.8).
/// Widget lama `RecipeCard` tetap dipakai di luar kedua layar itu.
class KartuResepV2 extends StatelessWidget {
  const KartuResepV2({
    super.key,
    required this.data,
    required this.onTap,
    this.width,
    this.aspectRatio = AppSizes.recipeImageAspect,
    this.padding = AppSpacing.md,
  });

  final RecipeWithMatch data;
  final VoidCallback onTap;
  final double? width;
  final double aspectRatio;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final recipe = data.recipe;
    final card = Material(
      color: AppColors.surface100,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: AspectRatio(
                  aspectRatio: aspectRatio,
                  child: ClipRRect(
                    borderRadius: AppRadius.fieldBorder,
                    child: Container(
                      color: AppColors.tileBg,
                      child: AppImage(
                        asset:
                            recipe.image == null || recipe.image!.trim().isEmpty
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
                ),
              ),
              Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.recipeTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _InfoLine(
                      icon: Icons.menu_book_outlined,
                      label: '${data.match.available} Bahan Tersedia',
                    ),
                    if (recipe.cookTimeMinutes != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _InfoLine(
                        icon: Icons.schedule,
                        label: '${recipe.cookTimeMinutes} mnt',
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return width == null ? card : SizedBox(width: width, child: card);
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: AppSizes.iconInfo,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.recipeInfo,
          ),
        ),
      ],
    );
  }
}
