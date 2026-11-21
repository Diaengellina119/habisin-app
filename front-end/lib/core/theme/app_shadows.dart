import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Bayangan dari design.md 13.1 [F].
///
/// Nilai di sini boleh literal karena berkas ini berada di `core/theme`.
abstract final class AppShadows {
  /// Bayangan kartu: warna `shadowTint`, blur 16, offset (0, 2), tanpa spread.
  static const card = [
    BoxShadow(
      color: AppColors.shadowTint,
      blurRadius: 16,
      offset: Offset(0, 2),
    ),
  ];

  /// Bayangan chip filter aktif di S1 (13.4): blur 8, warna `chipActiveShadow`.
  static const chipActive = [
    BoxShadow(color: AppColors.chipActiveShadow, blurRadius: 8),
  ];
}
