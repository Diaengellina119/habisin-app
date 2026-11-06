import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pantry_card.dart';

/// S12 Daftar Bahan Tersimpan (PRD 10.6).
class PantryListPage extends ConsumerWidget {
  const PantryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pantry = ref.watch(activePantryProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return AppPage(
      title: 'Daftar Bahan Makanan',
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
            padding: const EdgeInsets.all(AppSpacing.screen),
            itemCount: items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) => PantryCard(
              item: items[index],
              categories: categories,
              onTap: () => context.push('/item/${items[index].id}'),
            ),
          );
        },
      ),
      bottom: FilledButton(
        onPressed: () => context.push('/add'),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
        ),
        child: const Text('Tambah Item +'),
      ),
    );
  }
}
