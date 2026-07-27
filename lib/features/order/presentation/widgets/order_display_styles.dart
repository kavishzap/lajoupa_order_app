import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Large, bold typography for kitchen and order screens.
class OrderDisplayStyles {
  OrderDisplayStyles._();

  static const double _bodySize = 19;
  static const double _headlineSize = 24;
  static const double _badgeSize = 16;

  static const TextStyle headline = TextStyle(
    fontSize: _headlineSize,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: _bodySize,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: _bodySize,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: AppColors.textSecondary,
  );

  static TextStyle bodyColored(Color color) => body.copyWith(color: color);

  static const TextStyle badge = TextStyle(
    fontSize: _badgeSize,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
}
