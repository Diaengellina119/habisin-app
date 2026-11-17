import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Layar sukses penuh (design.md 6.22), dipakai S4 dan S10.
class SuccessView extends StatefulWidget {
  const SuccessView({
    super.key,
    required this.eyebrow,
    required this.heading,
    required this.message,
    this.note,
    this.buttonLabel,
    this.onPressed,
    this.icon = Icons.verified,
  });

  final String eyebrow;
  final String heading;
  final Widget message;
  final String? note;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  State<SuccessView> createState() => _SuccessViewState();
}

class _SuccessViewState extends State<SuccessView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.9, end: 1)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.eyebrow,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.paragraph2Medium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ScaleTransition(
                  scale: _scale,
                  child: Icon(
                    widget.icon,
                    size: AppSizes.successIcon,
                    color: AppColors.primary500,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  widget.heading,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading2Bold,
                ),
                const SizedBox(height: AppSpacing.md),
                DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  style: AppTextStyles.paragraph2Secondary,
                  child: widget.message,
                ),
                if (widget.note != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    widget.note!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.label1Secondary,
                  ),
                ],
                if (widget.buttonLabel != null) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: widget.onPressed,
                      style: FilledButton.styleFrom(
                        minimumSize:
                            const Size.fromHeight(AppSizes.buttonLarge),
                      ),
                      child: Text(widget.buttonLabel!),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
