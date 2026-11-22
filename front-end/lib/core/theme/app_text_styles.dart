import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Skala tipografi dari design.md bagian 3.
abstract final class AppTextStyles {
  static TextStyle _style({
    required double size,
    required FontWeight weight,
    double height = 1.4,
    Color color = AppColors.text500,
  }) =>
      TextStyle(
        fontFamily: 'Poppins',
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
      );

  static final heading2Bold = _style(size: 32, weight: FontWeight.w700, height: 1.2);
  static final heading2SemiBold = _style(size: 32, weight: FontWeight.w600, height: 1.2);
  static final heading3SemiBold = _style(size: 28, weight: FontWeight.w600, height: 1.2);
  static final heading3Bold = _style(size: 28, weight: FontWeight.w700, height: 1.2);
  static final heading4SemiBold = _style(size: 24, weight: FontWeight.w600, height: 1.2);
  static final heading4Bold = _style(size: 24, weight: FontWeight.w700, height: 1.2);

  static final subheading1SemiBold = _style(size: 20, weight: FontWeight.w600);
  static final subheading1Bold = _style(size: 20, weight: FontWeight.w700);
  static final subheading2SemiBold = _style(size: 18, weight: FontWeight.w600);
  static final subheading2Medium = _style(size: 18, weight: FontWeight.w500);

  static final paragraph1Regular = _style(size: 16, weight: FontWeight.w400);
  static final paragraph1Medium = _style(size: 16, weight: FontWeight.w500);
  static final paragraph1SemiBold = _style(size: 16, weight: FontWeight.w600);
  static final paragraph1Bold = _style(size: 16, weight: FontWeight.w700);
  static final paragraph2Regular = _style(size: 14, weight: FontWeight.w400);
  static final paragraph2Medium = _style(size: 14, weight: FontWeight.w500);
  static final paragraph2SemiBold = _style(size: 14, weight: FontWeight.w600);
  static final paragraph2Bold = _style(size: 14, weight: FontWeight.w700);
  static final label1Regular = _style(size: 12, weight: FontWeight.w400);
  static final label1Medium = _style(size: 12, weight: FontWeight.w500);
  static final label1SemiBold = _style(size: 12, weight: FontWeight.w600);
  static final label1Bold = _style(size: 12, weight: FontWeight.w700);

  static final paragraph2Secondary = paragraph2Regular.copyWith(color: AppColors.textSecondary);
  static final label1Secondary = label1Regular.copyWith(color: AppColors.textSecondary);

  /// Dipakai untuk teks di atas warna Primary 500.
  static final paragraph2OnPrimary = paragraph2Regular.copyWith(color: AppColors.primary100);

  /// Emoji pada penampung gambar; ukuran dihitung dari token ukuran penampung.
  static TextStyle emoji(double size) => TextStyle(fontSize: size);

  /// Emoji pada keadaan kosong (design.md 6.13).
  static const emptyStateEmoji = TextStyle(fontSize: 30);

  // Penyelarasan Figma v1.2 (design.md 13.1). Token lama tidak diubah.
  static final screenTitle = _style(size: 18, weight: FontWeight.w700);
  static final sectionTitle = _style(size: 16, weight: FontWeight.w700);
  static final sectionLink =
      _style(size: 13, weight: FontWeight.w700).copyWith(color: AppColors.primary500);
  static final cardTitle =
      _style(size: 15, weight: FontWeight.w700).copyWith(color: AppColors.ink);
  static final cardMeta =
      _style(size: 13, weight: FontWeight.w400).copyWith(color: AppColors.ink);
  static final badgeText = _style(size: 12, weight: FontWeight.w600);
  static final chipText = _style(size: 14, weight: FontWeight.w400);
  static final heroLabel =
      _style(size: 12, weight: FontWeight.w400).copyWith(color: AppColors.text200);
  static final heroValue =
      _style(size: 20, weight: FontWeight.w700).copyWith(color: AppColors.text100);
  static final heroSave =
      _style(size: 16, weight: FontWeight.w500).copyWith(color: AppColors.amber);
  static final detailName =
      _style(size: 16, weight: FontWeight.w700).copyWith(color: AppColors.ink);
  static final detailLabel = paragraph2Regular.copyWith(color: AppColors.textSecondary);
  static final detailValue =
      _style(size: 16, weight: FontWeight.w700).copyWith(color: AppColors.ink);
  static final detailMeta =
      _style(size: 14, weight: FontWeight.w400).copyWith(color: AppColors.textSecondary);
  static final detailCaption =
      _style(size: 12, weight: FontWeight.w400).copyWith(color: AppColors.textSecondary);
  static final recipeTitle =
      _style(size: 14, weight: FontWeight.w700).copyWith(color: AppColors.ink);
  static final recipeInfo =
      _style(size: 12, weight: FontWeight.w400).copyWith(color: AppColors.textSecondary);
  static final bannerText =
      _style(size: 13, weight: FontWeight.w500).copyWith(color: AppColors.ink);
  static final detailScreenTitle =
      _style(size: 20, weight: FontWeight.w700).copyWith(color: AppColors.ink);
  static final detailTime =
      _style(size: 13, weight: FontWeight.w400).copyWith(color: AppColors.textSecondary);
  static final summaryLink =
      _style(size: 14, weight: FontWeight.w700).copyWith(color: AppColors.primary500);
  static final splashTitle =
      _style(size: 36, weight: FontWeight.w700).copyWith(color: AppColors.text500);
  static final splashTagline =
      paragraph1SemiBold.copyWith(color: AppColors.primary500);
  static final splashLoading =
      paragraph2SemiBold.copyWith(color: AppColors.textSecondary);
}
