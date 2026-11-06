import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_text_styles.dart';

/// Judul seksi dengan tautan aksi opsional.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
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
        Expanded(child: Text(title, style: AppTextStyles.subheading1SemiBold)),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

/// Jarak antar blok di dalam halaman.
class AppGap extends StatelessWidget {
  const AppGap({super.key, this.size = AppSpacing.lg});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(height: size);
}
