import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_text_styles.dart';
import 'empty_state.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(message!, style: AppTextStyles.paragraph2Secondary),
          ],
        ],
      ),
    );
  }
}

class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.error_outline,
      emoji: '⚠️',
      title: 'Terjadi kesalahan',
      message: message,
      action: onRetry == null
          ? null
          : FilledButton(onPressed: onRetry, child: Text(retryLabel)),
    );
  }
}
