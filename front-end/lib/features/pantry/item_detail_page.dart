import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/calc.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/pantry_item.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_dialog.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/recipe_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_chip.dart';
import '../recipes/cook_success_page.dart';

/// S3 Detail Bahan (PRD 10.6).
class ItemDetailPage extends ConsumerStatefulWidget {
  const ItemDetailPage({super.key, required this.id});

  final int id;

  @override
  ConsumerState<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  bool _busy = false;

  Future<void> _markCooked(PantryItem item) async {
    setState(() => _busy = true);
    try {
      final changed = await ref
          .read(pantryRepositoryProvider)
          .markCooked(item, DateTime.now());
      ref.read(dataVersionProvider.notifier).bump();
      if (!mounted) return;
      await context.push(
        '/cook-success',
        extra: CookSuccessData(
          savedIdr: changed.savedIdr ?? 0,
          savedCo2e: changed.savedCo2eKg ?? 0,
          count: 1,
          returnTo: '/pantry',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markWasted(PantryItem item) async {
    final confirmed = await showAppDialog(
      context,
      title: 'Buang bahan?',
      message: 'Tandai ${item.name} sebagai terbuang?',
      confirmLabel: 'Buang',
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(pantryRepositoryProvider).markWasted(item, DateTime.now());
      ref.read(dataVersionProvider.notifier).bump();
      if (!mounted) return;
      showAppSnackBar(context, '${item.name} ditandai terbuang.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemAsync = ref.watch(pantryItemProvider(widget.id));
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final item = itemAsync.value;

    return AppPage(
      title: 'Detail Bahan',
      body: itemAsync.when(
        loading: () => const AppLoading(),
        error: (error, stackTrace) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(pantryItemProvider(widget.id)),
        ),
        data: (value) {
          if (value == null) {
            return const AppErrorView(message: 'Bahan tidak ditemukan.');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.xxxl,
            ),
            children: [
              _TopCard(item: value, categories: categories),
              const SizedBox(height: AppSpacing.xxl),
              const SectionHeader(title: 'Informasi Penyimpanan'),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Lokasi Simpan',
                      value:
                          AppConstants.storageLabels[value.storage] ?? value.storage,
                    ),
                    _Divider(),
                    _InfoRow(
                      label: 'Tanggal Beli',
                      value: AppFormat.date(value.boughtAt),
                    ),
                    _Divider(),
                    _InfoRow(
                      label: 'Tanggal Kedaluwarsa',
                      value:
                          '${AppFormat.date(value.expiresAt)} (${daysLeftLabel(daysLeft(value.expiresAt, DateTime.now()))})',
                    ),
                    _Divider(),
                    _InfoRow(
                      label: 'Potensi Emisi Karbon',
                      value: AppFormat.carbon(value.co2eKg),
                      description: 'Estimasi',
                    ),
                  ],
                ),
              ),
              if (value.ingredientId != null) ...[
                const SizedBox(height: AppSpacing.xxl),
                _RecipeInspiration(ingredientId: value.ingredientId!),
              ],
              if (!value.isActive) ...[
                const SizedBox(height: AppSpacing.xxl),
                _StatusCard(item: value),
              ],
            ],
          );
        },
      ),
      bottom: item == null || !item.isActive
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: _busy ? null : () => _markCooked(item),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
                  ),
                  child: const Text('Sudah Dimasak'),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed:
                      _busy ? null : () => context.push('/edit/${item.id}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
                  ),
                  child: const Text('Edit Detail'),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _busy ? null : () => _markWasted(item),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger600,
                    minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
                  ),
                  child: const Text('Buang Bahan'),
                ),
              ],
            ),
    );
  }
}

class _TopCard extends StatelessWidget {
  const _TopCard({required this.item, required this.categories});

  final PantryItem item;
  final List<dynamic> categories;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryAvatar(
            categoryId: item.categoryId,
            categories: categories.cast(),
            size: AppSizes.avatarMedium,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTextStyles.subheading1SemiBold),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${AppFormat.decimal(item.quantity)} ${item.unit}',
                  style: AppTextStyles.paragraph2Secondary,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppFormat.rupiah(item.priceIdr),
                  style: AppTextStyles.paragraph2Medium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          item.isActive
              ? StatusChip(days: daysLeft(item.expiresAt, DateTime.now()))
              : _StatusBadge(status: item.status),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final cooked = status == 'cooked';
    final color = cooked ? AppColors.success800 : AppColors.danger700;
    final background = cooked ? AppColors.success100 : AppColors.danger100;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        cooked ? 'Sudah Dimasak' : 'Terbuang',
        style: AppTextStyles.label1SemiBold.copyWith(color: color),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.description,
  });

  final String label;
  final String value;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: AppTextStyles.paragraph2Secondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.paragraph2SemiBold,
                ),
                if (description != null)
                  Text(
                    description!,
                    style: AppTextStyles.label1Secondary,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Divider(height: AppSpacing.md);
}

class _RecipeInspiration extends ConsumerWidget {
  const _RecipeInspiration({required this.ingredientId});

  final int ingredientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesWithIngredientProvider(ingredientId));
    final all = ref
            .watch(recipesProvider((categoryId: null, query: '')))
            .value ??
        const [];
    final ids = (recipes.value ?? const []).map((r) => r.id).toList();
    final matches = all
        .where((entry) => ids.contains(entry.recipe.id))
        .take(5)
        .toList(growable: false);

    if (matches.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Inspirasi Masak',
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: AppSizes.recipeCardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: matches.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) => RecipeCard(
              data: matches[index],
              width: AppSizes.recipeCardWidth,
              onTap: () => context.push('/recipe/${matches[index].recipe.id}'),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.item});

  final PantryItem item;

  @override
  Widget build(BuildContext context) {
    final cooked = item.status == 'cooked';
    final changed = item.statusChangedAt == null
        ? null
        : DateTime.tryParse(item.statusChangedAt!);
    return AppCard(
      child: Row(
        children: [
          Icon(
            cooked ? Icons.check_circle_outline : Icons.delete_outline,
            color: cooked ? AppColors.success700 : AppColors.danger700,
            size: AppSizes.iconLarge,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cooked ? 'Sudah Dimasak' : 'Terbuang',
                  style: AppTextStyles.paragraph1SemiBold,
                ),
                if (changed != null)
                  Text(
                    AppFormat.dateTime(changed),
                    style: AppTextStyles.label1Secondary,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
