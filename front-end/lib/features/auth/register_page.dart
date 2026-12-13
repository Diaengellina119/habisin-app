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

/// S9 Daftar (PRD 10.4).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _passwordFocus = FocusNode();

  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  String? _confirmationError;
  String? _formError;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final phoneDigits = AppValidators.phoneDigits(_phone.text);
    final email = _email.text.trim().toLowerCase();
    final password = _password.text;
    final confirmation = _confirmation.text;

    setState(() {
      _nameError = AppValidators.isValidName(name)
          ? null
          : 'Nama lengkap minimal 2 karakter.';
      _phoneError = AppValidators.isValidPhoneDigits(phoneDigits)
          ? null
          : AppValidators.phoneError;
      _emailError =
          AppValidators.isValidEmail(email) ? null : AppValidators.emailError;
      _passwordError = AppValidators.isValidPassword(password)
          ? null
          : AppValidators.passwordError;
      _confirmationError = password == confirmation
          ? null
          : AppValidators.confirmationError;
      _formError = null;
    });
    if (_nameError != null ||
        _phoneError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmationError != null) {
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(sessionControllerProvider.notifier).register(
            name: name,
            phone: AppValidators.normalizePhone(phoneDigits),
            email: email,
            password: password,
            passwordConfirmation: confirmation,
          );
      if (!mounted) return;
      context.go('/login', extra: email);
      showAppSnackBar(context, 'Akun berhasil dibuat. Silakan masuk.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        if (error.offline) {
          _formError = 'Butuh koneksi internet untuk daftar.';
        } else {
          _nameError = error.firstError('name');
          _phoneError = error.firstError('phone');
          _emailError = error.firstError('email');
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
      title: 'Daftar Akun Baru',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Yuk Mulai Selamatkan Bumi!', style: AppTextStyles.heading4Bold),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Buat akun untuk mencadangkan data bahanmu.',
              style: AppTextStyles.paragraph2Secondary,
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppTextField(
              label: 'Nama Lengkap',
              controller: _name,
              hint: 'Nama kamu',
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              errorText: _nameError,
              autofillHints: const [AutofillHints.name],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Nomor Telepon',
              controller: _phone,
              hint: '812345678',
              prefixText: '+62 ',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(13),
              ],
              errorText: _phoneError,
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Email',
              controller: _email,
              hint: 'nama@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              errorText: _emailError,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPasswordField(
              label: 'Kata Sandi',
              controller: _password,
              hint: 'Buat kata sandi',
              textInputAction: TextInputAction.next,
              errorText: _passwordError,
              helperText:
                  'Minimal 8 karakter, memuat huruf kecil, kapital, dan simbol.',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPasswordField(
              label: 'Konfirmasi Kata Sandi',
              controller: _confirmation,
              hint: 'Ulangi kata sandi',
              textInputAction: TextInputAction.done,
              errorText: _confirmationError,
            ),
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
              onPressed: _loading ? null : _submit,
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
                  : const Text('Daftar Akun'),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sudah punya akun?',
                  style: AppTextStyles.paragraph2Secondary,
                ),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Masuk di sini'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
