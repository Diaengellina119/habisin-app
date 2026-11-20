import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/validators.dart';
import '../../data/remote/api_client.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/app_text_field.dart';

/// S16 Lupa Sandi dua langkah (PRD 10.4).
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _stepTwo = false;
  bool _loading = false;
  String? _emailError;
  String? _codeError;
  String? _passwordError;
  String? _confirmationError;
  String? _formError;
  String? _info;
  int _secondsLeft = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _sendCode({bool resend = false}) async {
    final email = _email.text.trim().toLowerCase();
    setState(() {
      _emailError = AppValidators.isValidEmail(email)
          ? null
          : AppValidators.emailError;
      _formError = null;
    });
    if (_emailError != null) return;

    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).forgotPassword(email);
      if (!mounted) return;
      setState(() {
        _stepTwo = true;
        _info = 'Jika email terdaftar, kode telah dikirim.';
      });
      _startCountdown();
      if (resend) {
        showAppSnackBar(context, 'Kode baru telah dikirim.');
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = error.offline ? 'Butuh koneksi internet.' : error.message;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reset() async {
    final code = AppValidators.onlyDigits(_code.text);
    final password = _password.text;
    final confirmation = _confirmation.text;
    setState(() {
      _codeError = code.length == 6 ? null : 'Kode harus 6 digit.';
      _passwordError = AppValidators.isValidPassword(password)
          ? null
          : AppValidators.passwordError;
      _confirmationError = password == confirmation
          ? null
          : AppValidators.confirmationError;
      _formError = null;
    });
    if (_codeError != null ||
        _passwordError != null ||
        _confirmationError != null) {
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).resetPassword(
            email: _email.text.trim().toLowerCase(),
            code: code,
            password: password,
            passwordConfirmation: confirmation,
          );
      if (!mounted) return;
      context.go('/login');
      showAppSnackBar(context, 'Kata sandi diperbarui. Silakan masuk.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        if (error.offline) {
          _formError = 'Butuh koneksi internet.';
        } else {
          _codeError = error.firstError('code');
          _passwordError = error.firstError('password');
          _formError = error.errors.isEmpty ? error.message : null;
        }
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Lupa Sandi',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Atur ulang kata sandi',
              style: AppTextStyles.heading4Bold,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _stepTwo
                  ? 'Masukkan kode 6 digit yang dikirim ke emailmu, lalu buat kata sandi baru.'
                  : 'Masukkan email akunmu. Kami akan mengirim kode 6 digit.',
              style: AppTextStyles.paragraph2Secondary,
            ),
            const SizedBox(height: AppSpacing.xxl),
            if (_info != null) ...[
              AppBanner(message: _info!),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppTextField(
              label: 'Email',
              controller: _email,
              hint: 'nama@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              errorText: _emailError,
              readOnly: _stepTwo,
            ),
            if (_stepTwo) ...[
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Kode Reset',
                controller: _code,
                hint: '6 digit',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                errorText: _codeError,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPasswordField(
                label: 'Kata Sandi Baru',
                controller: _password,
                hint: 'Kata sandi baru',
                textInputAction: TextInputAction.next,
                errorText: _passwordError,
                helperText:
                    'Minimal 8 karakter, memuat huruf kecil, kapital, dan simbol.',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPasswordField(
                label: 'Konfirmasi Kata Sandi Baru',
                controller: _confirmation,
                hint: 'Ulangi kata sandi baru',
                textInputAction: TextInputAction.done,
                errorText: _confirmationError,
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _secondsLeft > 0 || _loading
                      ? null
                      : () => _sendCode(resend: true),
                  child: Text(
                    _secondsLeft > 0
                        ? 'Kirim ulang kode ($_secondsLeft dtk)'
                        : 'Kirim ulang kode',
                  ),
                ),
              ),
            ],
            if (_formError != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppBanner(
                message: _formError!,
                icon: Icons.error_outline,
                danger: true,
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            FilledButton(
              onPressed: _loading
                  ? null
                  : _stepTwo
                      ? _reset
                      : _sendCode,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
              ),
              child: _loading
                  ? const SizedBox(
                      width: AppSizes.iconMedium,
                      height: AppSizes.iconMedium,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.progressStrokeSmall,
                        color: AppColors.surface100,
                      ),
                    )
                  : Text(
                      _stepTwo ? 'Atur Ulang Kata Sandi' : 'Kirim Kode',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
