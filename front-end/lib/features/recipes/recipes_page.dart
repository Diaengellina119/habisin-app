import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/calc.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/choice_chip.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/kartu_resep_v2.dart';

/// S6 Resep (PRD 10.7).
class RecipesPage extends ConsumerStatefulWidget {
  const RecipesPage({super.key});

  @override
  ConsumerState<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends ConsumerState<RecipesPage> {
  final _search = TextEditingController();
  bool _searching = false;
  int? _categoryId;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _query = '';
        _search.clear();
      }
    });
  }

  /// Tinggi kartu mengikuti isi (design.md 13.8).
  double _gridExtent(BuildContext context) => recipeGridExtent(context);

  @override
  Widget build(BuildContext context) {
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final recipes = ref.watch(
      recipesProvider((categoryId: _categoryId, query: _query)),
    );
    final matches = (recipes.value ?? const [])
        .where((entry) => isFullMatch(entry.match))
        .length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async => ref.read(dataVersionProvider.notifier).bump(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.lg,
            AppSpacing.screen,
            AppSpacing.xxxl,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Inspirasi Resep',
                    style: AppTextStyles.heading4Bold,
                  ),
                ),
                IconButton(
                  onPressed: _toggleSearch,
                  tooltip: _searching ? 'Tutup pencarian' : 'Cari resep',
                  icon: Icon(
                    _searching ? Icons.close : Icons.search,
                    size: AppSizes.icon,
                  ),
                ),
              ],
            ),
            if (_searching) ...[
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _search,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Cari judul atau nama bahan',
                  prefixIcon: Icon(Icons.search, size: AppSizes.iconMedium),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppChipRow(
              children: [
                AppChoiceChip(
                  label: 'Semua',
                  selected: _categoryId == null,
                  onTap: () => setState(() => _categoryId = null),
                ),
                for (final category in categories)
                  AppChoiceChip(
                    label: category.name,
                    selected: _categoryId == category.id,
                    onTap: () => setState(() => _categoryId = category.id),
                  ),
              ],
            ),
            if (matches > 0) ...[
              const SizedBox(height: AppSpacing.md),
              _BannerResepV2(
                message: 'Wah, ada $matches resep cocok untuk stokmu!',
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            recipes.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.xxxl),
                child: AppLoading(),
              ),
              error: (error, stackTrace) => AppErrorView(
                message: error.toString(),
                onRetry: () => ref.invalidate(recipesProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Resep tidak ditemukan',
                    message: _query.trim().isEmpty
                        ? 'Belum ada resep untuk kategori ini.'
                        : 'Coba kata kunci atau kategori lain.',
                  );
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: _gridExtent(context),
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                    ),
                    itemBuilder: (context, index) => KartuResepV2(
                      data: items[index],
                      aspectRatio: AppSizes.recipeImageAspectV2,
                      padding: AppSpacing.sm,
                      onTap: () =>
                          context.push('/recipe/${items[index].recipe.id}'),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Tinggi kartu grid S6 (design.md 13.8). Fungsi ini dipakai pengujian regresi
/// agar perhitungan tidak terpisah dari widget yang memakainya.
double recipeGridExtent(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  final width = MediaQuery.sizeOf(context).width;
  final cardWidth = (width -
          (AppSpacing.screen * 2) -
          (AppSpacing.xs * 2) -
          AppSpacing.md) /
      2;
  final imageHeight =
      (cardWidth - (AppSpacing.sm * 2)) / AppSizes.recipeImageAspectV2;
  // Tinggi baris alami font lebih besar dari fontSize. Memakai 1 menyebabkan
  // RenderFlex overflow di HP (teramati 9,7 px pada skala teks 1,24).
  // Faktor 1,35 juga memberi perkiraan ~190 dp pada skala 1,0 (design.md 13.8).
  final titleHeight = AppTextStyles.recipeTitle.fontSize! *
      (AppTextStyles.recipeTitle.height ?? 1.35) *
      2;
  final infoHeight = AppTextStyles.recipeInfo.fontSize! *
      (AppTextStyles.recipeInfo.height ?? 1.35) *
      2;
  final gaps = AppSpacing.xs * 2;
  return imageHeight +
      (titleHeight + infoHeight + gaps) * scale +
      (AppSpacing.sm * 2);
}

/// Banner resep S6 (design.md 13.8), menggantikan AppBanner biru hanya di sini.
class _BannerResepV2 extends StatelessWidget {
  const _BannerResepV2({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bannerYellow,
        borderRadius: AppRadius.fieldBorder,
      ),
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.bannerVertical,
        horizontal: AppSpacing.md,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_outlined,
            color: AppColors.amber,
            size: AppSizes.iconMedium,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(message, style: AppTextStyles.bannerText),
          ),
        ],
      ),
    );
  }
}
