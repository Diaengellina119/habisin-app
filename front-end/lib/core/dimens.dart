import 'package:flutter/widgets.dart';

/// Token jarak dan radius dari design.md bagian 4.
abstract final class AppSpacing {
  /// Jarak rapat antar baris teks di grid S13 (design.md 13.12/13.13).
  static const tight = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  static const huge = 40.0;
  static const screen = 16.0;

  // Penyelarasan Figma v1.2 (design.md bagian 13).
  static const xs2 = 6.0;
  static const sectionGap = 7.0;
  static const sectionCards = 15.0;
  static const cardHorizontal = 15.0;
  static const metaGap = 16.0;
  static const headerPad = 25.0;
  static const badgeVertical = 4.0;
  static const badgeHorizontal = 12.0;
  static const chipVertical = 9.0;
  static const chipHorizontal = 24.0;
  static const heroPad = 12.0;
  static const heroButtonVertical = 8.0;
  static const heroButtonHorizontal = 12.0;
  static const sheetOverlap = 24.0;
  static const bannerVertical = 10.0;
}

abstract final class AppRadius {
  static const bar = 4.0;
  static const field = 12.0;
  static const card = 16.0;
  static const dialog = 20.0;
  static const full = 999.0;

  /// Hanya untuk ekspresi BorderRadius.
  static const fieldBorder = BorderRadius.all(Radius.circular(field));
  static const cardBorder = BorderRadius.all(Radius.circular(card));
  static const dialogBorder = BorderRadius.all(Radius.circular(dialog));

  // Penyelarasan Figma v1.2 (design.md 13.1).
  static const tile = 8.0;
  static const chipPill = 40.0;
  static const sheet = 24.0;
  static const tileBorder = BorderRadius.all(Radius.circular(tile));
  static const chipPillBorder = BorderRadius.all(Radius.circular(chipPill));
  static const sheetBorder = BorderRadius.vertical(top: Radius.circular(sheet));
}

abstract final class AppSizes {
  static const hairline = 1.0;
  static const touch = 48.0;
  static const titleBar = 56.0;
  static const buttonSmall = 32.0;
  static const buttonMedium = 44.0;
  static const buttonLarge = 52.0;
  static const field = 52.0;
  static const avatar = 40.0;
  static const avatarMedium = 64.0;
  static const avatarLarge = 96.0;
  static const addButton = 56.0;

  static const iconSmall = 16.0;
  static const iconMedium = 20.0;
  static const icon = 24.0;
  static const iconLarge = 32.0;
  static const successIcon = 96.0;

  static const chip = 24.0;
  static const filterChip = 36.0;
  static const navBar = 64.0;
  static const navIndicator = 3.0;
  static const unreadDot = 8.0;
  static const cardAccent = 4.0;
  static const articleImage = 88.0;
  static const articleHeroAspect = 16 / 9;
  static const recipeCardWidth = 160.0;
  static const recipeCardHeight = 260.0;
  static const recipeImageAspect = 4 / 3;
  static const logo = 72.0;
  static const logoLarge = 88.0;
  static const splashPillHeight = 32.0;
  static const chartBarWidth = 24.0;
  static const chartRingWidth = 28.0;
  static const chartAxisHeight = 28.0;
  static const dialogIcon = 56.0;
  static const settingRow = 56.0;
  static const emptyIcon = 64.0;
  static const nutrition = 14.0;
  static const progressStroke = 10.0;
  static const progressStrokeSmall = 2.0;
  static const maxDropdownHeight = 240.0;
  static const photoThumb = 56.0;
  static const barValueGap = 4.0;
  static const chartHeight = 180.0;

  // Penyelarasan Figma v1.2 (design.md bagian 13).
  static const tile = 48.0;
  static const tileLarge = 76.0;
  static const heroIcon = 36.0;
  static const heroHalo = 154.0;
  static const statusDot = 24.0;
  static const recipeCardV2Width = 200.0;
  static const recipeHeroHeight = 240.0;
  static const progressWidth = 120.0;
  static const progressHeight = 6.0;
  static const splashLogo = 101.0;
  static const splashHaloOuter = 146.0;
  static const splashHaloInner = 128.0;
  static const backCircle = 40.0;
  static const iconInfo = 14.0;
  static const buttonMediumV2 = 46.0;
  static const recipeImageAspectV2 = 16 / 10;
  /// Ruang cadangan kecil di bawah baris info kartu grid S6 (13.8).
  static const recipeCardInfoReserve = 8.0;
  /// `Align(heightFactor: 0.82)` membuat pusat blok logo berada di 41% tinggi.
  static const splashContentHeightFactor = 0.82;
  /// Posisi bilah pemuatan sekitar 90% tinggi layar (13.10).
  static const splashProgressTop = 0.9;
}
