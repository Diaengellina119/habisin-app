import 'package:flutter/material.dart';

import '../../core/calc.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../data/models/pantry_item.dart';
import 'category_avatar.dart';
import 'status_chip.dart';

/// Kartu bahan dengan garis penanda status di kiri (design.md 6.4).
class PantryCard extends StatelessWidget {
  const PantryCard({
    super.key,
    required this.item,
    required this.onTap,
    this.categories = const [],
    this.now,
  });

  final PantryItem item;
  final VoidCallback onTap;
  final List<Category> categories;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(item.expiresAt, now ?? DateTime.now());

    return Material(
      color: AppColors.background300,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: AppSizes.cardAccent, color: statusAccent(days)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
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
                            Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.paragraph1SemiBold,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${AppConstants.storageLabels[item.storage] ?? item.storage}'
                              ' • ${AppFormat.decimal(item.quantity)} ${item.unit}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.paragraph2Secondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      StatusChip(days: days),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
