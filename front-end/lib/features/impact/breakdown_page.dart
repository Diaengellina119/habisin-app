import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../data/models/pantry_item.dart';
import '../../data/repositories/savings_repository.dart';
import '../../shared/widgets/app_image.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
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
                    AppSpacing.xxl,
                    AppSpacing.xs,
                    AppSpacing.xxl,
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
    final carbonValue = cooked ? item.savedCo2eKg : item.co2eKg;
    final carbon = AppFormat.carbon(carbonValue);
    final changedAt = item.statusChangedAt == null
        ? null
        : DateTime.tryParse(item.statusChangedAt!);

    final statusColor = cooked ? AppColors.primary500 : AppColors.danger600;
    final amountIsNull = cooked ? item.savedIdr == null : item.priceIdr == null;
    final amountColor = amountIsNull ? AppColors.ink : statusColor;
    final carbonColor = carbonValue == null ? AppColors.ink : statusColor;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.cardBorder,
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.cardHorizontal,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: AppRadius.tileBorder,
              child: Container(
                width: AppSizes.tile,
                height: AppSizes.tile,
                color: AppColors.tileBg,
                child: AppImage(
                  asset: 'categories/${item.categoryId}.png',
                  fit: BoxFit.cover,
                  width: AppSizes.tile,
                  height: AppSizes.tile,
                  placeholder: SizedBox(
                    width: AppSizes.tile,
                    height: AppSizes.tile,
                    child: Center(
                      child: Text(
                        _emoji(),
                        style: AppTextStyles.emoji(AppSizes.icon),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.metaGap),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final rightWidth = constraints.maxWidth / 2;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          _StatusBadge(cooked: cooked),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.tight),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              '${AppFormat.decimal(item.quantity)} ${item.unit}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.cardMeta,
                            ),
                          ),
                          SizedBox(
                            width: rightWidth,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                amount,
                                maxLines: 1,
                                softWrap: false,
                                style: AppTextStyles.cardMeta.copyWith(
                                  color: amountColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.tight),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: changedAt == null
                                ? const SizedBox.shrink()
                                : Text(
                                    AppFormat.date(changedAt),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.label1Secondary,
                                  ),
                          ),
                          SizedBox(
                            width: rightWidth,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                carbon,
                                maxLines: 1,
                                softWrap: false,
                                style: AppTextStyles.cardMeta.copyWith(
                                  color: carbonColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _emoji() {
    for (final category in categories) {
      if (category.id == item.categoryId) {
        final icon = category.icon?.trim();
        if (icon != null && icon.isNotEmpty) return icon;
      }
    }
    return switch (item.categoryId) {
      1 => '🥬',
      2 => '🍗',
      3 => '🐟',
      4 => '🥚',
      5 => '🍎',
      _ => '🍽️',
    };
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.cooked});

  final bool cooked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.badgeVertical,
        horizontal: AppSpacing.badgeHorizontal,
      ),
      decoration: BoxDecoration(
        color: cooked ? AppColors.primary500 : AppColors.danger600,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        cooked ? 'Sudah Dimasak' : 'Terbuang',
        style: AppTextStyles.badgeText.copyWith(color: AppColors.surface100),
      ),
    );
  }
}
