import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../data/models/category.dart';
import 'app_image.dart';

/// Emoji kategori di dalam lingkaran Primary 100 (design.md 5).
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.categoryId,
    this.categories = const [],
    this.size = AppSizes.touch,
  });

  final int categoryId;
  final List<Category> categories;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: AppImage(
          asset: 'categories/$categoryId.png',
          width: size,
          height: size,
          placeholder: AppImagePlaceholder(
            emoji: _emoji(),
            size: size,
            semanticLabel: 'Kategori',
          ),
        ),
      ),
    );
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
}
