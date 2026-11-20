import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Keadaan kosong dari design.md 6.13.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.emoji,
    this.action,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  final String title;
  final String? message;
  final IconData? icon;
  final String? emoji;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.emptyIcon,
              height: AppSizes.emptyIcon,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primary100,
                shape: BoxShape.circle,
              ),
              child: emoji != null
                  ? Text(emoji!, style: AppTextStyles.emptyStateEmoji)
                  : Icon(
                      icon ?? Icons.inbox_outlined,
                      size: AppSizes.iconLarge,
                      color: AppColors.primary700,
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.paragraph1SemiBold,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyles.paragraph2Secondary,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
