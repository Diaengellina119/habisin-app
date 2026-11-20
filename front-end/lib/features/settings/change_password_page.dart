import 'package:flutter/material.dart';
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

/// S15 Ubah Kata Sandi (PRD 10.10).
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _saving = false;
  String? _currentError;
  String? _passwordError;
  String? _confirmationError;
  String? _formError;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final current = _current.text;
    final password = _password.text;
    final confirmation = _confirmation.text;

    setState(() {
      _formError = null;
      _currentError =
          current.isEmpty ? 'Kata sandi saat ini wajib diisi.' : null;
      _passwordError = AppValidators.isValidPassword(password)
          ? null
          : AppValidators.passwordError;
      _confirmationError = password == confirmation
          ? null
          : AppValidators.confirmationError;
    });
    if (_currentError != null ||
        _passwordError != null ||
        _confirmationError != null) {
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).changePassword(
            currentPassword: current,
            newPassword: password,
            confirmation: confirmation,
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Kata sandi diperbarui.');
      context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        if (error.offline) {
          _formError = 'Butuh koneksi internet.';
        } else {
          _currentError = error.firstError('current_password');
          _passwordError = error.firstError('password');
          _formError = error.errors.isEmpty ? error.message : null;
        }
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Ubah Kata Sandi',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xl,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          Text(
            'Gunakan kata sandi yang kuat agar akunmu tetap aman.',
            style: AppTextStyles.paragraph2Secondary,
          ),
          if (_formError != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppBanner(
              message: _formError!,
              icon: Icons.error_outline,
              danger: true,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppPasswordField(
            label: 'Kata Sandi Saat Ini',
            controller: _current,
            hint: 'Masukkan kata sandi saat ini',
            errorText: _currentError,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_currentError != null) setState(() => _currentError = null);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPasswordField(
            label: 'Kata Sandi Baru',
            controller: _password,
            hint: 'Minimal 8 karakter',
            helperText:
                'Minimal 8 karakter, memuat huruf kecil, kapital, dan simbol.',
            errorText: _passwordError,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPasswordField(
            label: 'Konfirmasi Kata Sandi Baru',
            controller: _confirmation,
            hint: 'Ulangi kata sandi baru',
            errorText: _confirmationError,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_confirmationError != null) {
                setState(() => _confirmationError = null);
              }
            },
          ),
        ],
      ),
      bottom: FilledButton(
        onPressed: _saving ? null : _save,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
          backgroundColor: AppColors.primary500,
        ),
        child: _saving
            ? const SizedBox(
                width: AppSizes.iconMedium,
                height: AppSizes.iconMedium,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.progressStrokeSmall,
                  color: AppColors.surface100,
                ),
              )
            : const Text('Simpan'),
      ),
    );
  }
}
