import 'package:flutter/material.dart';

import '../../core/calc.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/category.dart';
import '../../data/models/pantry_item.dart';
import 'app_image.dart';

/// Badge status sesuai design.md 13.3: tanpa ikon, dibedakan oleh teks.
class StatusBadgeV2 extends StatelessWidget {
  const StatusBadgeV2({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (days) {
      < 0 => ('Lewat ${-days} hari', AppColors.danger600, AppColors.surface100),
      0 => ('Hari ini', AppColors.danger600, AppColors.surface100),
      1 => ('Besok', AppColors.badgeYellow, AppColors.ink),
      2 => ('Lusa', AppColors.badgeYellow, AppColors.ink),
      _ => ('$days Hari Lagi', AppColors.primary500, AppColors.surface100),
    };

    return Semantics(
      label: 'Status bahan: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.badgeVertical,
          horizontal: AppSpacing.badgeHorizontal,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          label,
          style: AppTextStyles.badgeText.copyWith(color: foreground),
        ),
      ),
    );
  }
}

/// Kartu bahan sesuai design.md 13.2: putih, bayangan, tanpa garis penanda.
class KartuBahanV2 extends StatelessWidget {
  const KartuBahanV2({
    super.key,
    required this.categoryId,
    required this.title,
    required this.location,
    required this.amount,
    this.categories = const [],
    this.badgeDays,
    this.trailing,
    this.onTap,
  });

  factory KartuBahanV2.fromItem({
    required PantryItem item,
    required List<Category> categories,
    required DateTime now,
    required VoidCallback onTap,
  }) {
    return KartuBahanV2(
      categoryId: item.categoryId,
      categories: categories,
      title: item.name,
      location: AppConstants.storageLabels[item.storage] ?? item.storage,
      amount: '${AppFormat.decimal(item.quantity)} ${_satuan(item.unit)}',
      badgeDays: daysLeft(item.expiresAt, now),
      onTap: onTap,
    );
  }

  final int categoryId;
  final String title;
  final String location;
  final String amount;
  final List<Category> categories;
  final int? badgeDays;
  final Widget? trailing;
  final VoidCallback? onTap;

  static String _satuan(String unit) {
    final value = unit.trim().toLowerCase();
    if (value == 'kg') return 'Kg';
    if (value == 'gr' || value == 'g') return 'gr';
    return unit;
  }

  String _emoji() {
    for (final category in categories) {
      if (category.id == categoryId) {
        final icon = category.icon?.trim();
        if (icon != null && icon.isNotEmpty) return icon;
      }
    }
    return switch (categoryId) {
      1 => '🥬',
      2 => '🍗',
      3 => '🐟',
      4 => '🥚',
      5 => '🍎',
      _ => '🍽️',
    };
  }

  @override
  Widget build(BuildContext context) {
    final ujung = <Widget>[
      if (badgeDays != null) ...[
        const SizedBox(width: AppSpacing.sm),
        StatusBadgeV2(days: badgeDays!),
      ],
      if (trailing != null) ...[
        const SizedBox(width: AppSpacing.sm),
        trailing!,
      ],
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.cardBorder,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.lg,
              horizontal: AppSpacing.cardHorizontal,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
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
                            asset: 'categories/$categoryId.png',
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.cardTitle,
                            ),
                            const SizedBox(height: AppSpacing.xs2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.cardMeta,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.metaGap),
                                Text(
                                  amount,
                                  maxLines: 1,
                                  style: AppTextStyles.cardMeta,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                for (final widget in ujung) widget,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
