import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_image.dart';

/// Logo Habisin dari `assets/images/logo.png` (design.md 6.19).
///
/// Lingkaran mengikuti warna latar layar; bila berkas logo tidak ada, isi
/// lingkaran jatuh ke huruf "H" dan tidak melempar galat.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    required this.background,
    required this.foreground,
    required this.size,
  });

  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: ClipOval(
        child: AppImage(
          asset: 'logo.png',
          fit: BoxFit.contain,
          width: size,
          height: size,
          placeholder: Text(
            'H',
            style: AppTextStyles.heading2Bold.copyWith(color: foreground),
          ),
          semanticLabel: AppConstants.appName,
        ),
      ),
    );
  }
}
