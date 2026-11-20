import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_dialog.dart';
import '../../shared/widgets/app_image.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/segmented_control.dart';
import 'cook_success_page.dart';

/// S6b Detail Resep (PRD 10.7).
class RecipeDetailPage extends ConsumerStatefulWidget {
  const RecipeDetailPage({super.key, required this.id});

  final int id;

  @override
  ConsumerState<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends ConsumerState<RecipeDetailPage> {
  String _tab = 'bahan';
  bool _expandedSummary = false;
  bool _busy = false;

  Future<void> _cook(RecipeDetail detail) async {
    final items = detail.statuses
        .where((status) => status.isMain && status.stock != null)
        .map((status) => status.stock!)
        .toList(growable: false);
    if (items.isEmpty) return;

    final confirmed = await showAppDialog(
      context,
      title: 'Tandai ${items.length} bahan sebagai sudah dimasak?',
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 180),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: AppSizes.iconSmall,
                        color: AppColors.primary500,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          item.name,
                          style: AppTextStyles.paragraph2Regular,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      confirmLabel: 'Masak',
      icon: Icons.restaurant_outlined,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      final session = await ref.read(sessionControllerProvider.future);
      final userId = session.userId;
      if (userId == null) return;
      final changed = await ref
          .read(recipeRepositoryProvider)
          .cookRecipe(userId, widget.id, now: DateTime.now());
      ref.read(dataVersionProvider.notifier).bump();
      if (!mounted) return;

      final savedIdr = changed.fold<int>(
        0,
        (sum, item) => sum + (item.savedIdr ?? 0),
      );
      final savedCo2e = changed.fold<double>(
        0,
        (sum, item) => sum + (item.savedCo2eKg ?? 0),
      );
      await context.push(
        '/cook-success',
        extra: CookSuccessData(
          savedIdr: savedIdr,
          savedCo2e: savedCo2e,
          count: changed.length,
          returnTo: '/recipes',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(recipeDetailProvider(widget.id));
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final detail = detailAsync.value;

    return AppPage(
      title: 'Detail Resep',
      body: detailAsync.when(
        loading: () => const AppLoading(),
        error: (error, stackTrace) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(recipeDetailProvider(widget.id)),
        ),
        data: (value) {
          if (value == null) {
            return const AppErrorView(message: 'Resep tidak ditemukan.');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.xxxl,
            ),
            children: [
              ClipRRect(
                borderRadius: AppRadius.cardBorder,
                child: Container(
                  height: AppSizes.chartHeight,
                  color: AppColors.background400,
                  alignment: Alignment.center,
                  child: AppImage(
                    asset: (value.recipe.image == null ||
                            value.recipe.image!.trim().isEmpty)
                        ? null
                        : 'recipes/${value.recipe.image}',
                    width: double.infinity,
                    height: double.infinity,
                    placeholder: const AppImagePlaceholder(
                      emoji: '🍽️',
                      size: AppSizes.successIcon,
                      semanticLabel: 'Resep',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                value.recipe.title,
                style: AppTextStyles.subheading1SemiBold,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  if (value.recipe.cookTimeMinutes != null) ...[
                    const Icon(
                      Icons.schedule,
                      size: AppSizes.nutrition,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${value.recipe.cookTimeMinutes} menit',
                      style: AppTextStyles.label1Secondary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  const Icon(
                    Icons.menu_book_outlined,
                    size: AppSizes.nutrition,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${value.match.available} Bahan Tersedia',
                    style: AppTextStyles.label1Secondary,
                  ),
                ],
              ),
              if (value.recipe.summary != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  value.recipe.summary!,
                  maxLines: _expandedSummary ? null : 3,
                  overflow: _expandedSummary
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: AppTextStyles.paragraph2Secondary,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => setState(
                      () => _expandedSummary = !_expandedSummary,
                    ),
                    child: Text(_expandedSummary ? 'Sembunyikan' : 'Selengkapnya'),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppSegmentedControl<String>(
                options: const [
                  SegmentOption(value: 'bahan', label: 'Bahan'),
                  SegmentOption(value: 'cara', label: 'Cara Masak'),
                ],
                selected: _tab,
                onChanged: (value) => setState(() => _tab = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_tab == 'bahan')
                _IngredientTab(detail: value, categories: categories)
              else
                _StepsTab(steps: value.recipe.steps),
            ],
          );
        },
      ),
      bottom: detail == null
          ? null
          : FilledButton(
              onPressed: _busy || detail.match.available == 0
                  ? null
                  : () => _cook(detail),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
              ),
              child: _busy
                  ? const SizedBox(
                      width: AppSizes.iconMedium,
                      height: AppSizes.iconMedium,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.progressStrokeSmall,
                        color: AppColors.surface100,
                      ),
                    )
                  : const Text('Sudah Dimasak'),
            ),
    );
  }
}

class _IngredientTab extends StatelessWidget {
  const _IngredientTab({required this.detail, required this.categories});

  final RecipeDetail detail;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < detail.statuses.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _IngredientRow(status: detail.statuses[i], categories: categories),
        ],
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.status, required this.categories});

  final RecipeIngredientStatus status;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final stock = status.stock;
    final quantity = status.row.quantity;
    final unit = status.row.unit ?? '';
    final needed = quantity == null
        ? unit
        : '${AppFormat.decimal(quantity)} $unit'.trim();
    final subtitle = stock != null
        ? '${AppConstants.storageLabels[stock.storage] ?? stock.storage} • '
            '${AppFormat.decimal(stock.quantity)} ${stock.unit}'
        : status.isMain
            ? 'Butuh $needed'
            : needed;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          CategoryAvatar(
            categoryId: stock?.categoryId ?? 1,
            categories: categories,
            size: AppSizes.avatar,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.row.name,
                  style: AppTextStyles.paragraph2SemiBold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(subtitle, style: AppTextStyles.label1Secondary),
              ],
            ),
          ),
          if (status.isMain)
            Icon(
              stock == null ? Icons.cancel : Icons.check_circle,
              color: stock == null
                  ? AppColors.danger600
                  : AppColors.primary500,
              size: AppSizes.iconMedium,
            ),
        ],
      ),
    );
  }
}

class _StepsTab extends StatelessWidget {
  const _StepsTab({required this.steps});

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
                    style: AppTextStyles.label1SemiBold
                        .copyWith(color: AppColors.primary700),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    steps[i],
                    style: AppTextStyles.paragraph2Regular,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
