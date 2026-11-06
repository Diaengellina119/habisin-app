import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../data/models/pantry_item.dart';
import '../../data/repositories/savings_repository.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/segmented_control.dart';

/// S13 Rincian Bahan (PRD 10.8).
class BreakdownPage extends ConsumerStatefulWidget {
  const BreakdownPage({super.key, this.period = SavingsPeriod.month});

  final SavingsPeriod period;

  @override
  ConsumerState<BreakdownPage> createState() => _BreakdownPageState();
}

class _BreakdownPageState extends ConsumerState<BreakdownPage> {
  late SavingsPeriod _period = widget.period;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(breakdownProvider(_period));
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];

    return AppPage(
      title: 'Rincian Bahan',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: AppSegmentedControl<SavingsPeriod>(
              options: [
                SegmentOption(
                  value: SavingsPeriod.month,
                  label: 'Bulan ini (${AppFormat.monthYear(DateTime.now())})',
                ),
                const SegmentOption(
                  value: SavingsPeriod.all,
                  label: 'Semua Waktu',
                ),
              ],
              selected: _period,
              onChanged: (value) => setState(() => _period = value),
            ),
          ),
          Expanded(
            child: items.when(
              loading: () => const AppLoading(),
              error: (error, stackTrace) => AppErrorView(
                message: error.toString(),
                onRetry: () => ref.invalidate(breakdownProvider(_period)),
              ),
              data: (rows) {
                if (rows.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada bahan yang selesai pada periode ini.',
                    message: 'Tandai bahan sebagai sudah dimasak atau terbuang.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.xxxl,
                  ),
                  itemCount: rows.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) => _BreakdownRow(
                    item: rows[index],
                    categories: categories,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.item, required this.categories});

  final PantryItem item;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final cooked = item.status == 'cooked';
    final amount = cooked
        ? (item.savedIdr == null ? '-' : AppFormat.rupiah(item.savedIdr))
        : (item.priceIdr == null ? '-' : '-${AppFormat.rupiah(item.priceIdr)}');
    final carbon = AppFormat.carbon(cooked ? item.savedCo2eKg : item.co2eKg);
    final changedAt = item.statusChangedAt == null
        ? null
        : DateTime.tryParse(item.statusChangedAt!);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryAvatar(
            categoryId: item.categoryId,
            categories: categories,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTextStyles.paragraph2SemiBold),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${AppFormat.decimal(item.quantity)} ${item.unit}',
                  style: AppTextStyles.label1Secondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                _StatusBadge(cooked: cooked),
                if (changedAt != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppFormat.date(changedAt),
                    style: AppTextStyles.label1Secondary,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                textAlign: TextAlign.right,
                style: AppTextStyles.paragraph2SemiBold.copyWith(
                  color: cooked ? AppColors.success700 : AppColors.danger700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                carbon,
                textAlign: TextAlign.right,
                style: AppTextStyles.label1Secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.cooked});

  final bool cooked;

  @override
  Widget build(BuildContext context) {
    final background =
        cooked ? AppColors.success100 : AppColors.danger100;
    final foreground = cooked ? AppColors.success800 : AppColors.danger700;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              cooked ? Icons.check_circle_outline : Icons.error_outline,
              size: AppSizes.nutrition,
              color: foreground,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              cooked ? 'Sudah Dimasak' : 'Terbuang',
              style: AppTextStyles.label1SemiBold.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
