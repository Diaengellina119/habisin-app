import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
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
import '../../shared/widgets/kartu_resep_v2.dart';
import '../recipes/cook_success_page.dart';
import 'item_detail_v2.dart';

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
              TopCardV2(
                item: value,
                categories: categories,
                now: DateTime.now(),
              ),
              const SizedBox(height: AppSpacing.xl),
              StorageInfoCardV2(item: value, now: DateTime.now()),
              if (value.ingredientId != null) ...[
                const SizedBox(height: AppSpacing.xxl),
                _RecipeInspiration(
                  ingredientId: value.ingredientId!,
                  name: value.name,
                ),
              ],
              if (value.isActive) ...[
                const SizedBox(height: AppSpacing.xxl),
                DetailActionsV2(
                  busy: _busy,
                  onCooked: () => _markCooked(value),
                  onEdit: () => context.push('/edit/${value.id}'),
                  onWasted: () => _markWasted(value),
                ),
              ],
              if (!value.isActive) ...[
                const SizedBox(height: AppSpacing.xxl),
                _StatusCard(item: value),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Kelompok tombol aksi S3 di dalam konten yang di-scroll (design.md 6.1a).
class DetailActions extends StatelessWidget {
  const DetailActions({
    super.key,
    required this.busy,
    required this.onCooked,
    required this.onEdit,
    required this.onWasted,
  });

  final bool busy;
  final VoidCallback onCooked;
  final VoidCallback onEdit;
  final VoidCallback onWasted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: busy ? null : onCooked,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.buttonMedium),
          ),
          child: const Text('Sudah Dimasak'),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: busy ? null : onEdit,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.buttonMedium),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                ),
                child: const Text('Edit Detail'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton(
                onPressed: busy ? null : onWasted,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger600,
                  minimumSize: const Size.fromHeight(AppSizes.buttonMedium),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                ),
                child: const Text('Buang Bahan'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecipeInspiration extends ConsumerWidget {
  const _RecipeInspiration({required this.ingredientId, required this.name});

  final int ingredientId;
  final String name;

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
        Row(
          children: [
            Expanded(
              child: Text(
                'Inspirasi Masak Dari $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sectionTitle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('Lihat Semua', style: AppTextStyles.sectionLink),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionCards),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < matches.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                KartuResepV2(
                  data: matches[i],
                  width: AppSizes.recipeCardV2Width,
                  padding: AppSpacing.md,
                  aspectRatio: AppSizes.recipeImageAspect,
                  onTap: () =>
                      context.push('/recipe/${matches[i].recipe.id}'),
                ),
              ],
            ],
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
