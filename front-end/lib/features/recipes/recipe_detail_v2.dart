import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/pantry_item.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../shared/widgets/app_image.dart';
import '../../shared/widgets/kartu_bahan_v2.dart';

/// Isi S6b (design.md 13.9): foto, lembar putih, ringkasan, pemilih segmen,
/// dan tab. Logika dan urutan data tidak diubah.
class RecipeDetailBodyV2 extends StatelessWidget {
  const RecipeDetailBodyV2({
    super.key,
    required this.detail,
    required this.categories,
    required this.ingredients,
    required this.tab,
    required this.expanded,
    required this.onTabChanged,
    required this.onToggleSummary,
  });

  final RecipeDetail detail;
  final List<Category> categories;
  final List<Ingredient> ingredients;
  final String tab;
  final bool expanded;
  final ValueChanged<String> onTabChanged;
  final VoidCallback onToggleSummary;

  @override
  Widget build(BuildContext context) {
    final recipe = detail.recipe;
    final asset = recipe.image == null || recipe.image!.trim().isEmpty
        ? null
        : 'recipes/${recipe.image}';

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Foto tetap 240 dp; lembar ditumpangkan 24 dp di atas bagian bawahnya
        // memakai Stack. Margin negatif tidak dipakai karena Flutter menolaknya.
        Stack(
          children: [
            SizedBox(
              height: AppSizes.recipeHeroHeight,
              width: double.infinity,
              child: AppImage(
                asset: asset,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: const AppImagePlaceholder(
                  emoji: '🍽️',
                  size: AppSizes.successIcon,
                  semanticLabel: 'Resep',
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: AppSizes.recipeHeroHeight - AppSpacing.sheetOverlap,
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface100,
                    borderRadius: AppRadius.sheetBorder,
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              recipe.title,
                              style: AppTextStyles.detailScreenTitle,
                            ),
                          ),
                          if (recipe.cookTimeMinutes != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.xs),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.schedule,
                                    size: AppSizes.iconInfo,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    '${recipe.cookTimeMinutes} menit',
                                    style: AppTextStyles.detailTime,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (recipe.summary != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        if (!expanded)
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: recipe.summary,
                                  style: AppTextStyles.paragraph2Secondary,
                                ),
                                TextSpan(
                                  text: ' Selengkapnya',
                                  style: AppTextStyles.summaryLink,
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = onToggleSummary,
                                ),
                              ],
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          )
                        else ...[
                          Text(
                            recipe.summary!,
                            style: AppTextStyles.paragraph2Secondary,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Bahan dan takaran',
                            style: AppTextStyles.sectionTitle,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final row in detail.rows) ...[
                            Text(
                              _takeText(row.name, row.quantity, row.unit),
                              style: AppTextStyles.paragraph2Secondary,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: onToggleSummary,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: AppTextStyles.summaryLink,
                              ),
                              child: const Text('Sembunyikan'),
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      SegmentV2(selected: tab, onChanged: onTabChanged),
                      const SizedBox(height: AppSpacing.lg),
                      if (tab == 'bahan')
                        Column(
                          children: [
                            for (final status in detail.statuses)
                              if (status.row.ingredientId != null) ...[
                                _IngredientRowV2(
                                  status: status,
                                  categories: categories,
                                  ingredients: ingredients,
                                ),
                                const SizedBox(height: AppSpacing.md),
                              ],
                          ],
                        )
                      else
                        StepsTabV2(steps: recipe.steps),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  String _takeText(String name, double? quantity, String? unit) {
    final amount = quantity == null
        ? (unit ?? '').trim()
        : '${AppFormat.decimal(quantity)} ${unit ?? ''}'.trim();
    return amount.isEmpty ? name : '$name, $amount';
  }
}

/// Pemilih segmen Bahan | Cara Masak (13.9). Widget lama tetap dipakai di luar
/// S6b.
class SegmentV2 extends StatelessWidget {
  const SegmentV2({super.key, required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.touch,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.chipPillBorder,
        border: Border.all(color: AppColors.primary500, width: AppSizes.hairline),
      ),
      child: Row(
        children: [
          for (final option in const ['bahan', 'cara']) ...[
            Expanded(
              child: Semantics(
                button: true,
                selected: selected == option,
                child: Material(
                  color: selected == option
                      ? AppColors.primary500
                      : AppColors.surface100,
                  borderRadius: AppRadius.chipPillBorder,
                  child: InkWell(
                    onTap: () => onChanged(option),
                    borderRadius: AppRadius.chipPillBorder,
                    child: Center(
                      child: Text(
                        option == 'bahan' ? 'Bahan' : 'Cara Masak',
                        style: AppTextStyles.paragraph2SemiBold.copyWith(
                          color: selected == option
                              ? AppColors.surface100
                              : AppColors.primary500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu bahan S6b: gambar kategori bahan itu sendiri, tanpa badge.
class _IngredientRowV2 extends StatelessWidget {
  const _IngredientRowV2({
    required this.status,
    required this.categories,
    required this.ingredients,
  });

  final RecipeIngredientStatus status;
  final List<Category> categories;
  final List<Ingredient> ingredients;

  @override
  Widget build(BuildContext context) {
    final stock = status.stock;
    final categoryId = _categoryId(stock);
    final location = stock == null
        ? 'Belum Tersedia'
        : AppConstants.storageLabels[stock.storage] ?? stock.storage;
    final amount = stock == null
        ? ''
        : '${AppFormat.decimal(stock.quantity)} ${stock.unit}';

    return KartuBahanV2(
      categoryId: categoryId,
      categories: categories,
      title: status.row.name,
      location: location,
      amount: amount,
      trailing: Container(
        width: AppSizes.statusDot,
        height: AppSizes.statusDot,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: stock == null ? AppColors.danger600 : AppColors.primary500,
          shape: BoxShape.circle,
        ),
        child: Icon(
          stock == null ? Icons.close : Icons.check,
          size: AppSizes.iconSmall,
          color: AppColors.surface100,
        ),
      ),
    );
  }

  int _categoryId(PantryItem? stock) {
    final id = status.row.ingredientId;
    if (id != null) {
      for (final ingredient in ingredients) {
        if (ingredient.id == id) return ingredient.categoryId;
      }
    }
    return stock?.categoryId ?? 1;
  }
}

/// Tab Cara Masak tidak diubah isinya, hanya memakai gaya teks yang sama.
class StepsTabV2 extends StatelessWidget {
  const StepsTabV2({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return Text(
        'Cara masak belum tersedia.',
        style: AppTextStyles.paragraph2Secondary,
      );
    }
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppSizes.chip,
                  height: AppSizes.chip,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary100,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: AppTextStyles.label1SemiBold.copyWith(
                      color: AppColors.primary700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(steps[i], style: AppTextStyles.paragraph2Regular),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
