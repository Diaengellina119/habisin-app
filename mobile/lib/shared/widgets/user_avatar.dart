import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Avatar bulat: foto lokal atau inisial (design.md 6.23).
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.name,
    this.photoPath,
    this.size = AppSizes.avatar,
  });

  final String? name;
  final String? photoPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final file = photoPath == null || photoPath!.isEmpty
        ? null
        : File(photoPath!);
    final fallback = _Initials(name: name, size: size);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary100, width: AppSpacing.xs),
      ),
      clipBehavior: Clip.antiAlias,
      child: file == null
          ? fallback
          : Image.file(
              file,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});

  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = (name ?? '').trim();
    final initials = value.isEmpty
        ? '?'
        : value
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part.substring(0, 1).toUpperCase())
            .join();

    return Container(
      color: AppColors.primary100,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: (size >= AppSizes.avatarLarge
                ? AppTextStyles.heading3SemiBold
                : AppTextStyles.paragraph1SemiBold)
            .copyWith(color: AppColors.primary700),
      ),
    );
  }
}
