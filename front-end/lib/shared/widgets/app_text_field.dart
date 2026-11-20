import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Kolom isian dengan label di atas dan galat berbentuk pil (design.md 6.10).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.prefixText,
    this.suffix,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.autofillHints,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final Widget? suffix;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.paragraph2Medium),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          obscureText: obscureText,
          maxLines: obscureText ? 1 : maxLines,
          minLines: minLines,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          enabled: enabled,
          style: AppTextStyles.paragraph1Regular,
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefixText,
            suffixIcon: suffix,
            error: errorText == null ? null : const SizedBox.shrink(),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _FieldError(message: errorText!),
        ] else if (helperText != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(helperText!, style: AppTextStyles.label1Secondary),
        ],
      ],
    );
  }
}

/// Kolom kata sandi dengan tombol tampilkan/sembunyikan.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.textInputAction,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  bool _visible = false;

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: _controller,
      hint: widget.hint,
      errorText: widget.errorText,
      helperText: widget.helperText,
      textInputAction: widget.textInputAction,
      obscureText: !_visible,
      onChanged: widget.onChanged,
      autofillHints: const [AutofillHints.password],
      suffix: Semantics(
        button: true,
        label: _visible ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
        child: IconButton(
          onPressed: () => setState(() => _visible = !_visible),
          icon: Icon(
            _visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: AppSizes.iconMedium,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: AppColors.danger100,
          borderRadius: AppRadius.fieldBorder,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              size: AppSizes.iconSmall,
              color: AppColors.danger700,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.label1Medium.copyWith(
                  color: AppColors.danger700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
