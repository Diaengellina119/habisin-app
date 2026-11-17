import 'package:flutter/widgets.dart';

/// Token jarak dan radius dari design.md bagian 4.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  static const huge = 40.0;
  static const screen = 16.0;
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
}
