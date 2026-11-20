import 'package:flutter/material.dart';

import '../../core/calc.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Chip status bahan: selalu ikon + teks, bukan warna saja (design.md 2.3).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final status = freshStatus(days);
    final (background, foreground, icon) = switch (status) {
      FreshStatus.fresh => (
          AppColors.success100,
          AppColors.success800,
          Icons.check_circle_outline,
        ),
      FreshStatus.soon => (
          AppColors.warning100,
          AppColors.warning900,
          Icons.schedule,
        ),
      FreshStatus.critical => (
          AppColors.danger100,
          AppColors.danger700,
          Icons.error_outline,
        ),
    };
    final label = daysLeftLabel(days);

    return Semantics(
      label: 'Status bahan: $label',
      child: Container(
        height: AppSizes.chip,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.nutrition, color: foreground),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTextStyles.label1SemiBold.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

Color statusAccent(int days) => switch (freshStatus(days)) {
      FreshStatus.fresh => AppColors.success600,
      FreshStatus.soon => AppColors.warning500,
      FreshStatus.critical => AppColors.danger600,
    };
