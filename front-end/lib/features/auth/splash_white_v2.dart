import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Frame putih S0 (design.md 13.10). Logo ditampilkan apa adanya dari
/// `assets/images/logo.png`, tanpa latar atau klip yang digambar kode. Hanya dua
/// lingkaran halo yang digambar di belakangnya. Frame hijau lama tidak diubah.
class SplashWhiteFrameV2 extends StatelessWidget {
  const SplashWhiteFrameV2({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    // Kelompok logo berada di tengah area di atas blok pemuatan (13.10).
    final loadingArea = height * (1 - AppSizes.splashProgressTop);
    return ColoredBox(
      color: AppColors.surface100,
      child: Column(
        children: [
          const Spacer(),
          const _LogoBlock(),
          const Spacer(),
          SizedBox(
            height: loadingArea,
            child: const Align(
              alignment: Alignment.topCenter,
              child: _LoadingBlock(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoBlock extends StatelessWidget {
  const _LogoBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: AppSizes.splashHaloOuter,
          height: AppSizes.splashHaloOuter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _Halo(size: AppSizes.splashHaloOuter, color: AppColors.haloOuter),
              _Halo(size: AppSizes.splashHaloInner, color: AppColors.haloInner),
              Image.asset(
                'assets/images/logo.png',
                width: AppSizes.splashLogo,
                height: AppSizes.splashLogo,
                fit: BoxFit.contain,
                semanticLabel: AppConstants.appName,
                errorBuilder: (context, error, stackTrace) => Text(
                  'H',
                  style: AppTextStyles.heading2Bold.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Habisin', style: AppTextStyles.splashTitle),
        const SizedBox(height: AppSpacing.sm),
        Text(AppConstants.tagline, style: AppTextStyles.splashTagline),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppConstants.taglineLong,
          textAlign: TextAlign.center,
          style: AppTextStyles.paragraph2Secondary,
        ),
      ],
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _LoadingBlock extends StatelessWidget {
  const _LoadingBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: AppSizes.progressWidth,
          height: AppSizes.progressHeight,
          child: LinearProgressIndicator(
            backgroundColor: AppColors.chipIdleBg,
            color: AppColors.primary500,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Memuat data bahan dapur...',
          textAlign: TextAlign.center,
          style: AppTextStyles.splashLoading,
        ),
      ],
    );
  }
}
