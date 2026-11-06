import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Dialog konfirmasi/acara mengikuti design.md 6.11.
Future<bool> showAppDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? body,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  bool destructive = false,
  IconData icon = Icons.help_outline,
  bool showCancel = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: !destructive,
    builder: (context) {
      return Dialog(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.dialogIcon,
                height: AppSizes.dialogIcon,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppSizes.iconLarge,
                  color: destructive
                      ? AppColors.danger700
                      : AppColors.primary700,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.subheading1SemiBold,
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.paragraph2Secondary,
                ),
              ],
              if (body != null) ...[
                const SizedBox(height: AppSpacing.md),
                body,
              ],
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  if (showCancel) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(cancelLabel),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: destructive
                          ? FilledButton.styleFrom(
                              backgroundColor: AppColors.danger600,
                            )
                          : null,
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
