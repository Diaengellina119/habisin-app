import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/kartu_bahan_v2.dart';

/// S12 Daftar Bahan Tersimpan (PRD 10.6).
class PantryListPage extends ConsumerWidget {
  const PantryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pantry = ref.watch(activePantryProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back, size: AppSizes.iconSmall),
        ),
        title: const Text('Daftar Bahan Makanan'),
        titleTextStyle: AppTextStyles.screenTitle,
      ),
      body: pantry.when(
        loading: () => const AppLoading(),
        error: (error, stackTrace) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(activePantryProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              emoji: '🥬',
              title: 'Belum ada bahan',
              message: 'Ketuk + untuk mencatat belanjaanmu.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.huge,
            ),
            itemCount: items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) => KartuBahanV2.fromItem(
              item: items[index],
              categories: categories,
              now: DateTime.now(),
              onTap: () => context.push('/item/${items[index].id}'),
            ),
          );
        },
      ),
      bottomNavigationBar: PinnedBottomBar(
        child: FilledButton(
          onPressed: () => context.push('/add'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
          ),
          child: const Text('Tambah Item +'),
        ),
      ),
    );
  }
}
