import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/calc.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../shared/widgets/app_dialog.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import 'cook_success_page.dart';
import 'recipe_detail_v2.dart';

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

  /// PRD 10.7: kartu S6b membuka S3 untuk stok terdekat, lalu menghitung ulang
  /// status seluruh baris saat kembali (stok bisa berubah di S3).
  Future<void> _openStock(int stockId) async {
    await context.push('/item/$stockId');
    if (!mounted) return;
    ref.invalidate(recipeDetailProvider(widget.id));
  }

  Future<void> _cook(RecipeDetail detail) async {
    final stok = detail.statuses.expand((status) => status.candidates).toList();
    final ringkasan = cookConfirmation(planCooking(detail.rows, stok));
    if (ringkasan.isEmpty) return;

    final confirmed = await showAppDialog(
      context,
      title: 'Kurangi stok untuk ${ringkasan.length} bahan?',
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 180),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final baris in ringkasan)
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
                          baris.grams == null
                              ? baris.name
                              : '${baris.name}, '
                                  '${AppFormat.recipeAmount(baris.grams)} gr',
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

    final ingredients = ref.watch(ingredientsProvider(null)).value ?? const [];
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: AppSizes.backCircle,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.screen),
          child: Container(
            width: AppSizes.backCircle,
            height: AppSizes.backCircle,
            decoration: const BoxDecoration(
              color: AppColors.surface100,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(
                Icons.arrow_back,
                size: AppSizes.iconMedium,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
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
          return RecipeDetailBodyV2(
            detail: value,
            categories: categories,
            ingredients: ingredients,
            tab: _tab,
            expanded: _expandedSummary,
            onTabChanged: (tab) => setState(() => _tab = tab),
            onToggleSummary: () =>
                setState(() => _expandedSummary = !_expandedSummary),
            onOpenStock: _openStock,
          );
        },
      ),
      bottomNavigationBar: detail == null
          ? null
          : PinnedBottomBar(
              child: FilledButton.icon(
                onPressed: _busy || !detail.hasCookableStock
                    ? null
                    : () => _cook(detail),
                icon: _busy
                    ? const SizedBox(
                        width: AppSizes.iconMedium,
                        height: AppSizes.iconMedium,
                        child: CircularProgressIndicator(
                          strokeWidth: AppSizes.progressStrokeSmall,
                          color: AppColors.surface100,
                        ),
                      )
                    : const Icon(Icons.check, size: AppSizes.iconMedium),
                label: const Text('Sudah Dimasak'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary500,
                  foregroundColor: AppColors.surface100,
                  disabledBackgroundColor: AppColors.background600,
                  disabledForegroundColor: AppColors.text300,
                  minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
                  shape: const StadiumBorder(),
                  textStyle: AppTextStyles.paragraph1Bold.copyWith(
                    color: AppColors.surface100,
                  ),
                ),
              ),
            ),
    );
  }
}

