import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';

/// Kartu hero S1 sesuai design.md 13.5: emisi dan rupiah dipisah menjadi dua
/// bagian dalam satu kartu. Data dan tujuan tombol tetap seperti sebelumnya.
class HomeHeroCardV2 extends StatelessWidget {
  const HomeHeroCardV2({
    super.key,
    required this.totals,
    required this.onDetail,
  });

  final Map<String, num>? totals;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final co2 = totals?['co2e'] ?? 0;
    final idr = totals?['idr'] ?? 0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.cardBorder,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: AppColors.primary500,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -AppSpacing.lg,
                  top: -AppSpacing.xl,
                  child: Container(
                    width: AppSizes.heroHalo,
                    height: AppSizes.heroHalo,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary400.withValues(alpha: 0.3),
                        width: AppSpacing.sm,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.heroPad),
                  child: Row(
                    children: [
                      Container(
                        width: AppSizes.heroIcon,
                        height: AppSizes.heroIcon,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary100.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.eco_outlined,
                          color: AppColors.surface100,
                          size: AppSizes.iconMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Emisi Karbon Berhasil Dicegah',
                              style: AppTextStyles.heroLabel,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${AppFormat.carbonValue(co2)} kg CO₂e',
                              style: AppTextStyles.heroValue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.badgeYellow.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.card),
              ),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.heroPad,
              horizontal: AppSpacing.headerPad,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '+Hemat ${AppFormat.rupiah(idr)}',
                    style: AppTextStyles.heroSave,
                  ),
                ),
                OutlinedButton(
                  onPressed: onDetail,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.background200,
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.text200),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.heroButtonVertical,
                      horizontal: AppSpacing.heroButtonHorizontal,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                    textStyle: AppTextStyles.badgeText.copyWith(color: AppColors.ink),
                  ),
                  child: const Text('Lihat Detail'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
