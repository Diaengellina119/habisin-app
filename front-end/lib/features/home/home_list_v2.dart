import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';

/// Judul seksi "Bahan Hampir Kedaluwarsa" (design.md 13.5): judul satu baris
/// dan tautan "Lihat Semua" di kanan. Widget lama tetap dipakai seksi lain.
class S1SectionHeaderV2 extends StatelessWidget {
  const S1SectionHeaderV2({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sectionTitle,
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: AppTextStyles.sectionLink,
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

/// Chip filter S1 (design.md 13.4): pil, dapat digulir ke samping,
/// chip terakhir boleh terpotong. Perilaku filter tidak berubah.
class S1FilterChipRowV2 extends StatelessWidget {
  const S1FilterChipRowV2({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            _S1FilterChipV2(
              label: labels[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _S1FilterChipV2 extends StatelessWidget {
  const _S1FilterChipV2({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: SizedBox(
        height: AppSizes.touch,
        child: Center(
          child: Material(
            color: selected ? AppColors.success600 : AppColors.chipIdleBg,
            borderRadius: AppRadius.chipPillBorder,
            clipBehavior: Clip.antiAlias,
            elevation: 0,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.chipPillBorder,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.chipPillBorder,
                  border: selected
                      ? null
                      : Border.all(
                          color: AppColors.chipIdleBorder,
                          width: AppSizes.hairline,
                        ),
                  boxShadow: selected ? AppShadows.chipActive : null,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.chipVertical,
                  horizontal: AppSpacing.chipHorizontal,
                ),
                child: Text(
                  label,
                  style: AppTextStyles.chipText.copyWith(
                    color: selected ? AppColors.surface100 : AppColors.text500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
