import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Memuat gambar dari `assets/images/`.
///
/// [asset] adalah path relatif di dalam folder itu, misalnya
/// `recipes/ayam-kecap.jpg` atau `categories/1.png`. Kolom `image` yang null,
/// kosong, maupun berkas yang tidak ada jatuh ke [placeholder] tanpa melempar
/// galat (PRD 7 dan design.md 6.20).
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.asset,
    required this.placeholder,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final String? asset;
  final Widget placeholder;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final name = asset?.trim();
    if (name == null || name.isEmpty) return placeholder;

    return Image.asset(
      'assets/images/$name',
      fit: fit,
      width: width,
      height: height,
      semanticLabel: semanticLabel,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}

/// Penampung lingkaran Primary 100 berisi emoji (design.md 5 dan 6.20).
class AppImagePlaceholder extends StatelessWidget {
  const AppImagePlaceholder({
    super.key,
    required this.emoji,
    this.size = AppSizes.touch,
    this.semanticLabel,
  });

  final String emoji;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary100,
          shape: BoxShape.circle,
        ),
        child: Text(
          emoji,
          style: AppTextStyles.emoji(size * 0.5),
          semanticsLabel: semanticLabel,
        ),
      ),
    );
  }
}
