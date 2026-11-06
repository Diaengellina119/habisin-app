import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/success_view.dart';

/// S10 Login Sukses. Otomatis ke Beranda setelah 2 detik.
class LoginSuccessPage extends StatefulWidget {
  const LoginSuccessPage({super.key});

  @override
  State<LoginSuccessPage> createState() => _LoginSuccessPageState();
}

class _LoginSuccessPageState extends State<LoginSuccessPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _goHome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _goHome() {
    if (!mounted) return;
    _timer?.cancel();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _goHome,
      behavior: HitTestBehavior.opaque,
      child: SuccessView(
        eyebrow: 'Login Sukses',
        heading: 'Selamat!',
        message: Text(
          'Kamu kini menjadi salah satu pahlawan yang mengurangi food waste.',
          textAlign: TextAlign.center,
          style: AppTextStyles.paragraph2Secondary,
        ),
        note: 'Membuka Beranda...',
        icon: Icons.verified,
      ),
    );
  }
}
