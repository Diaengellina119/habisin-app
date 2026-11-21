import 'package:flutter/material.dart';

/// Palet dari design.md bagian 2.1. Jangan menambah warna lain di widget.
abstract final class AppColors {
  // Primary
  static const primary100 = Color(0xFFCEF8CF);
  static const primary200 = Color(0xFFA0F1AA);
  static const primary300 = Color(0xFF6AD682);
  static const primary400 = Color(0xFF40AE63);
  static const primary500 = Color(0xFF13783E);
  static const primary600 = Color(0xFF0D673C);
  static const primary700 = Color(0xFF095639);
  static const primary800 = Color(0xFF064534);
  static const primary900 = Color(0xFF033930);

  // Text
  static const text100 = Color(0xFFF3F3F3);
  static const text200 = Color(0xFFE8E8E8);
  static const text300 = Color(0xFFBBBBBB);
  static const text400 = Color(0xFF878787);
  static const text500 = Color(0xFF1E1E1E);
  static const text600 = Color(0xFF191516);
  static const text700 = Color(0xFF150F10);
  static const text800 = Color(0xFF11090B);
  static const text900 = Color(0xFF0E0508);

  // Background
  static const background100 = Color(0xFFFDFDFD);
  static const background200 = Color(0xFFF8F8F8);
  static const background300 = Color(0xFFF3F3F3);
  static const background400 = Color(0xFFEEEEEE);
  static const background500 = Color(0xFFEBEBEB);
  static const background600 = Color(0xFFE6E6E6);

  // Surface
  static const surface100 = Color(0xFFFFFFFF);
  static const surface200 = Color(0xFFF9FAFC);
  static const surface300 = Color(0xFFF2F5F8);
  static const surface400 = Color(0xFFECEFF5);
  static const surface500 = Color(0xFFE5EAF1);
  static const surface600 = Color(0xFFDFE5EE);

  // Success
  static const success100 = Color(0xFFE3FBD6);
  static const success200 = Color(0xFFC3F7AE);
  static const success300 = Color(0xFF96E881);
  static const success400 = Color(0xFF6BD25D);
  static const success500 = Color(0xFF33B52F);
  static const success600 = Color(0xFF229B29);
  static const success700 = Color(0xFF178226);
  static const success800 = Color(0xFF0E6823);
  static const success900 = Color(0xFF095621);

  // Info
  static const info100 = Color(0xFFDEECFE);
  static const info200 = Color(0xFFBDD8FE);
  static const info300 = Color(0xFF9CC2FE);
  static const info400 = Color(0xFF83AEFD);
  static const info500 = Color(0xFF5A8EFC);
  static const info600 = Color(0xFF416DD8);
  static const info700 = Color(0xFF2D50B5);
  static const info800 = Color(0xFF1C3692);
  static const info900 = Color(0xFF112478);

  // Warning
  static const warning100 = Color(0xFFFFF9CD);
  static const warning200 = Color(0xFFFFF19B);
  static const warning300 = Color(0xFFFFE769);
  static const warning400 = Color(0xFFFFDD43);
  static const warning500 = Color(0xFFFFCD05);
  static const warning600 = Color(0xFFDBAB03);
  static const warning700 = Color(0xFFB78B02);
  static const warning800 = Color(0xFF936D01);
  static const warning900 = Color(0xFF7A5800);

  // Danger
  static const danger100 = Color(0xFFFFE7D8);
  static const danger200 = Color(0xFFFFC9B2);
  static const danger300 = Color(0xFFFFA58B);
  static const danger400 = Color(0xFFFF826F);
  static const danger500 = Color(0xFFFF493F);
  static const danger600 = Color(0xFFDB2E33);
  static const danger700 = Color(0xFFB71F31);
  static const danger800 = Color(0xFF93142D);
  static const danger900 = Color(0xFF7A0C2B);

  /// Satu-satunya warna di luar palet; kontras 5,74:1 di atas putih.
  static const textSecondary = Color(0xFF666666);

  // Penyelarasan Figma v1.2 (design.md 13.1). Token lama tidak diubah.
  static const ink = Color(0xFF0A2533);
  static const tileBg = Color(0xFFE6EBF2);
  static const badgeYellow = Color(0xFFF1C40F);
  static const amber = Color(0xFFF39C12);
  static const chipIdleBg = Color(0xFFF1F5F5);

  /// #8A94A6 dengan alfa 20% (0x33).
  static const chipIdleBorder = Color(0x338A94A6);

  /// #053336 dengan alfa 10% (0x1A).
  static const shadowTint = Color(0x1A053336);

  /// #6AA3A6 dengan alfa 10% (0x1A), untuk bayangan chip aktif S1 (13.4).
  /// Nama token ini tidak tertulis di 13.1, dicatat di DECISIONS.md.
  static const chipActiveShadow = Color(0x1A6AA3A6);

  /// `badgeYellow` alfa 15% untuk banner S6 (13.8). Nama tidak tertulis di
  /// 13.1, dicatat di DECISIONS.md.
  static final bannerYellow = badgeYellow.withValues(alpha: 0.15);

  /// Dua halo Splash putih (13.10): Primary 100 alfa 25% dan 60%.
  static final haloOuter = primary100.withValues(alpha: 0.25);
  static final haloInner = primary100.withValues(alpha: 0.60);
}
