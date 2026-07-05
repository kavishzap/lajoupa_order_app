import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, outline, success, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.fullWidth = true,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool fullWidth;
  final double height;

  bool get _enabled => isEnabled && !isLoading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final child = _buildChild();

    Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        button = _PrimaryButton(
          onPressed: _enabled ? onPressed : null,
          height: height,
          child: child,
        );
      case AppButtonVariant.secondary:
        button = SizedBox(
          height: height,
          child: ElevatedButton(
            onPressed: _enabled ? onPressed : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              disabledBackgroundColor: AppColors.disabled,
              disabledForegroundColor: AppColors.disabledText,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: child,
          ),
        );
      case AppButtonVariant.outline:
        button = SizedBox(
          height: height,
          child: OutlinedButton(
            onPressed: _enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.borderStrong),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: child,
          ),
        );
      case AppButtonVariant.success:
        button = SizedBox(
          height: height,
          child: FilledButton(
            onPressed: _enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: AppColors.onSuccess,
              disabledBackgroundColor: AppColors.disabled,
              disabledForegroundColor: AppColors.disabledText,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: child,
          ),
        );
      case AppButtonVariant.danger:
        button = SizedBox(
          height: height,
          child: OutlinedButton(
            onPressed: _enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(
                color: AppColors.error.withValues(alpha: 0.45),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: child,
          ),
        );
    }

    if (!fullWidth) return button;

    return SizedBox(width: double.infinity, child: button);
  }

  Widget _buildChild() {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: variant == AppButtonVariant.outline ||
                  variant == AppButtonVariant.danger
              ? AppColors.accent
              : Colors.white,
        ),
      );
    }

    final text = Text(
      label,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    );

    if (icon == null) return text;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        text,
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.onPressed,
    required this.height,
    required this.child,
  });

  final VoidCallback? onPressed;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: enabled ? AppColors.accentGradient : null,
            color: enabled ? null : AppColors.disabled,
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: DefaultTextStyle(
              style: TextStyle(
                color: enabled ? AppColors.onAccent : AppColors.disabledText,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: enabled ? AppColors.onAccent : AppColors.disabledText,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
