import 'package:flutter/material.dart';

import '../dimens.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary500,
      onPrimary: AppColors.surface100,
      primaryContainer: AppColors.primary100,
      onPrimaryContainer: AppColors.primary700,
      secondary: AppColors.primary600,
      onSecondary: AppColors.surface100,
      secondaryContainer: AppColors.primary100,
      onSecondaryContainer: AppColors.primary700,
      tertiary: AppColors.info600,
      onTertiary: AppColors.surface100,
      error: AppColors.danger600,
      onError: AppColors.surface100,
      errorContainer: AppColors.danger100,
      onErrorContainer: AppColors.danger700,
      surface: AppColors.surface100,
      onSurface: AppColors.text500,
      surfaceContainerHighest: AppColors.background300,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.background600,
      outlineVariant: AppColors.background400,
      shadow: Colors.transparent,
      scrim: AppColors.text500,
      inverseSurface: AppColors.text500,
      onInverseSurface: AppColors.surface100,
      inversePrimary: AppColors.primary200,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: AppColors.surface100,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: AppTextStyles.heading2Bold,
        displayMedium: AppTextStyles.heading3SemiBold,
        displaySmall: AppTextStyles.heading4SemiBold,
        headlineLarge: AppTextStyles.subheading1SemiBold,
        headlineMedium: AppTextStyles.subheading2SemiBold,
        headlineSmall: AppTextStyles.subheading2Medium,
        titleLarge: AppTextStyles.subheading1SemiBold,
        titleMedium: AppTextStyles.paragraph1SemiBold,
        titleSmall: AppTextStyles.paragraph2SemiBold,
        bodyLarge: AppTextStyles.paragraph1Regular,
        bodyMedium: AppTextStyles.paragraph2Regular,
        bodySmall: AppTextStyles.label1Regular,
        labelLarge: AppTextStyles.paragraph2SemiBold,
        labelMedium: AppTextStyles.label1Medium,
        labelSmall: AppTextStyles.label1Regular,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface100,
        foregroundColor: AppColors.text500,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: AppSizes.titleBar,
        titleTextStyle: AppTextStyles.subheading2SemiBold,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.background300,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary500,
          foregroundColor: AppColors.surface100,
          disabledBackgroundColor: AppColors.background600,
          disabledForegroundColor: AppColors.text300,
          minimumSize: const Size.fromHeight(AppSizes.buttonMedium),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.paragraph2SemiBold,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary500,
          disabledForegroundColor: AppColors.text300,
          minimumSize: const Size.fromHeight(AppSizes.buttonMedium),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          side: const BorderSide(color: AppColors.primary500),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.paragraph2SemiBold,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary500,
          minimumSize: const Size(AppSizes.touch, AppSizes.touch),
          textStyle: AppTextStyles.paragraph2SemiBold,
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background300,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        constraints: const BoxConstraints(minHeight: AppSizes.field),
        hintStyle: AppTextStyles.paragraph1Regular.copyWith(color: AppColors.textSecondary),
        labelStyle: AppTextStyles.paragraph2Medium.copyWith(color: AppColors.textSecondary),
        errorStyle: AppTextStyles.label1Medium.copyWith(color: AppColors.danger700),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.fieldBorder,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.fieldBorder,
          borderSide: BorderSide.none,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.fieldBorder,
          borderSide: BorderSide(color: AppColors.primary500, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.fieldBorder,
          borderSide: BorderSide(color: AppColors.danger600),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.fieldBorder,
          borderSide: BorderSide(color: AppColors.danger600, width: 2),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface100,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialogBorder),
        titleTextStyle: AppTextStyles.subheading1SemiBold,
        contentTextStyle: AppTextStyles.paragraph2Regular,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface100,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.dialog)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.text500,
        contentTextStyle: AppTextStyles.paragraph2Regular.copyWith(color: AppColors.surface100),
        actionTextColor: AppColors.primary200,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.fieldBorder),
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.background600,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary500,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.surface100
              : AppColors.surface100,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary500
              : AppColors.background600,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: AppColors.surface100,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialogBorder),
        headerBackgroundColor: AppColors.primary500,
        headerForegroundColor: AppColors.surface100,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface100,
        selectedItemColor: AppColors.primary500,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
