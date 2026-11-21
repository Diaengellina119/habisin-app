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
import '../../shared/widgets/app_image.dart';
import '../../shared/widgets/kartu_bahan_v2.dart';

/// Kartu atas S3 (design.md 13.7). Widget lama tidak diubah.
class TopCardV2 extends StatelessWidget {
  const TopCardV2({
    super.key,
    required this.item,
    required this.categories,
    required this.now,
  });

  final PantryItem item;
  final List<Category> categories;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.cardBorder,
        boxShadow: AppShadows.card,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.tileLarge,
            height: AppSizes.tileLarge,
            decoration: BoxDecoration(
              color: AppColors.tileBg,
              borderRadius: AppRadius.fieldBorder,
              border: Border.all(
                color: AppColors.chipIdleBorder,
                width: AppSizes.hairline,
              ),
            ),
            child: ClipRRect(
              borderRadius: AppRadius.fieldBorder,
              child: AppImage(
                asset: 'categories/${item.categoryId}.png',
                width: AppSizes.tileLarge,
                height: AppSizes.tileLarge,
                placeholder: Center(
                  child: Text(
                    _emoji(),
                    style: AppTextStyles.emoji(AppSizes.iconLarge),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.detailName,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    item.isActive
                        ? StatusBadgeV2(days: daysLeft(item.expiresAt, now))
                        : _StatusBadgeV2(status: item.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(
                      '${AppFormat.decimal(item.quantity)} ${item.unit}',
                      style: AppTextStyles.detailMeta,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        AppFormat.rupiah(item.priceIdr),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.detailMeta,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
    return '🍽️';
  }
}

class _StatusBadgeV2 extends StatelessWidget {
  const _StatusBadgeV2({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final cooked = status == 'cooked';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.badgeHorizontal,
        vertical: AppSpacing.badgeVertical,
      ),
      decoration: BoxDecoration(
        color: cooked ? AppColors.success500 : AppColors.danger600,
        borderRadius: AppRadius.chipPillBorder,
      ),
      child: Text(
        cooked ? 'Sudah Dimasak' : 'Terbuang',
        style: AppTextStyles.badgeText.copyWith(color: AppColors.surface100),
      ),
    );
  }
}

/// Kartu "Informasi Penyimpanan" S3: grid 2 kolom sama lebar (13.7).
class StorageInfoCardV2 extends StatelessWidget {
  const StorageInfoCardV2({super.key, required this.item, required this.now});

  final PantryItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(item.expiresAt, now);
    final status = freshStatus(days);
    final sisa = days < 0
        ? 'Lewat ${-days} hari'
        : days == 0
            ? 'Hari ini'
            : '$days hari';
    final expiryColor = switch (status) {
      FreshStatus.critical => AppColors.danger600,
      FreshStatus.soon => AppColors.warning700,
      FreshStatus.fresh => AppColors.primary500,
    };
    final emisi = item.co2eKg == null
        ? '-'
        : '~${AppFormat.carbon(item.co2eKg)}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.cardBorder,
        boxShadow: AppShadows.card,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Penyimpanan', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.lg),
          Table(
            defaultColumnWidth: const FlexColumnWidth(),
            children: [
              TableRow(
                children: [
                  _Cell(
                    label: 'Lokasi Simpan',
                    value: AppConstants.storageLabels[item.storage] ?? item.storage,
                    bottom: AppSpacing.lg,
                  ),
                  _Cell(
                    label: 'Tanggal Beli',
                    value: AppFormat.date(item.boughtAt),
                    bottom: AppSpacing.lg,
                  ),
                ],
              ),
              TableRow(
                children: [
                  _Cell(
                    label: 'Kedaluwarsa',
                    value: '${AppFormat.date(item.expiresAt)} ($sisa)',
                    color: expiryColor,
                    caption: item.ingredientId != null ? 'Perkiraan' : null,
                  ),
                  _Cell(
                    label: 'Potensi Emisi Karbon',
                    value: emisi,
                    color: AppColors.danger600,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.value,
    this.color,
    this.caption,
    this.bottom = 0,
  });

  final String label;
  final String value;
  final Color? color;
  final String? caption;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: AppSpacing.xs, bottom: bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.detailLabel),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTextStyles.detailValue.copyWith(color: color),
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(caption!, style: AppTextStyles.detailCaption),
          ],
        ],
      ),
    );
  }
}

/// Tombol aksi S3 (13.7). `DetailActions` lama tetap dipakai tes/lainnya.
class DetailActionsV2 extends StatelessWidget {
  const DetailActionsV2({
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
        FilledButton.icon(
          onPressed: busy ? null : onCooked,
          icon: const Icon(Icons.check, size: AppSizes.iconMedium),
          label: Text(
            'Sudah Dimasak',
            style: AppTextStyles.paragraph1Bold.copyWith(
              color: AppColors.surface100,
            ),
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: busy ? null : onEdit,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.buttonMediumV2),
                  side: const BorderSide(color: AppColors.primary500),
                  foregroundColor: AppColors.primary500,
                  shape: const StadiumBorder(),
                  textStyle: AppTextStyles.paragraph1Bold,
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
                  foregroundColor: AppColors.surface100,
                  minimumSize: const Size.fromHeight(AppSizes.buttonMediumV2),
                  shape: const StadiumBorder(),
                  textStyle: AppTextStyles.paragraph1Bold.copyWith(
                    color: AppColors.surface100,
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
