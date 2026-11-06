import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/success_view.dart';

/// Data apresiasi yang dibawa dari S3/S6b ke S4.
class CookSuccessData {
  const CookSuccessData({
    this.savedIdr = 0,
    this.savedCo2e = 0,
    this.count = 0,
    this.returnTo = '/pantry',
  });

  final int savedIdr;
  final double savedCo2e;
  final int count;
  final String returnTo;
}

/// S4 Masak Sukses (PRD 10.7).
class CookSuccessPage extends StatelessWidget {
  const CookSuccessPage({super.key, this.data});

  final CookSuccessData? data;

  @override
  Widget build(BuildContext context) {
    final value = data ?? const CookSuccessData();
    return SuccessView(
      eyebrow: 'Masak Sukses',
      heading: 'Luar Biasa!',
      message: _message(value),
      note: value.savedCo2e > 0 ? '*estimasi emisi' : null,
      buttonLabel: 'Tutup',
      onPressed: () => context.go(value.returnTo),
    );
  }

  Widget _message(CookSuccessData value) {
    final hasIdr = value.savedIdr > 0;
    final hasCo2 = value.savedCo2e > 0;
    if (!hasIdr && !hasCo2) {
      return Text(
        'Mantap, bahan terselamatkan!',
        textAlign: TextAlign.center,
        style: AppTextStyles.paragraph2Secondary,
      );
    }

    final spans = <InlineSpan>[];
    if (hasIdr && hasCo2) {
      spans
        ..add(const TextSpan(text: 'Kamu sudah mengurangi foodwaste dan menghemat biaya sebesar '))
        ..add(_strong(AppFormat.rupiah(value.savedIdr)))
        ..add(const TextSpan(text: ' dan mencegah ~'))
        ..add(_strong('${AppFormat.carbonValue(value.savedCo2e)} kg CO₂e*'))
        ..add(const TextSpan(text: ' emisi karbon'));
    } else if (hasIdr) {
      spans
        ..add(const TextSpan(text: 'Kamu sudah mengurangi foodwaste dan menghemat biaya sebesar '))
        ..add(_strong(AppFormat.rupiah(value.savedIdr)));
    } else {
      spans
        ..add(const TextSpan(text: 'Kamu sudah mengurangi foodwaste dan mencegah ~'))
        ..add(_strong('${AppFormat.carbonValue(value.savedCo2e)} kg CO₂e*'))
        ..add(const TextSpan(text: ' emisi karbon'));
    }

    return Text.rich(
      TextSpan(
        style: AppTextStyles.paragraph2Secondary,
        children: spans,
      ),
      textAlign: TextAlign.center,
    );
  }

  TextSpan _strong(String text) => TextSpan(
        text: text,
        style: AppTextStyles.paragraph2SemiBold.copyWith(
          color: AppColors.primary700,
        ),
      );
}
