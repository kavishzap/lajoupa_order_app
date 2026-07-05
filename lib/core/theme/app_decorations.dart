import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppDecorations {
  AppDecorations._();

  static BoxDecoration card({
    Color color = AppColors.surface,
    Color borderColor = AppColors.border,
    double radius = 18,
    bool elevated = true,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );
  }

  static BoxDecoration iconTile(Color background, {double radius = 16}) {
    return BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
    );
  }
}
