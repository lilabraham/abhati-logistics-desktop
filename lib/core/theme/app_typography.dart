import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract class AppTypography {
  static const _family = 'Inter';

  static const headline = TextStyle(
    fontFamily: _family, fontSize: 20, fontWeight: FontWeight.w600,
    height: 1.2, letterSpacing: -0.4, color: AppColors.textMain,
  );
  static const cardTitle = TextStyle(
    fontFamily: _family, fontSize: 16, fontWeight: FontWeight.w600,
    height: 1.25, letterSpacing: -0.2, color: AppColors.textMain,
  );
  static const body = TextStyle(
    fontFamily: _family, fontSize: 14, fontWeight: FontWeight.w400,
    height: 1.5, color: AppColors.textMain,
  );
  static const bodyMuted = TextStyle(
    fontFamily: _family, fontSize: 14, fontWeight: FontWeight.w400,
    height: 1.5, color: AppColors.textMuted,
  );
  static const caption = TextStyle(
    fontFamily: _family, fontSize: 12, fontWeight: FontWeight.w400,
    height: 1.4, color: AppColors.textMuted,
  );
  static const button = TextStyle(
    fontFamily: _family, fontSize: 14, fontWeight: FontWeight.w500,
    height: 1.2,
  );
  static const label = TextStyle(
    fontFamily: _family, fontSize: 11.5, fontWeight: FontWeight.w700,
    letterSpacing: 0.3, color: AppColors.textMuted,
  );

  static const pageTitle = TextStyle(
    fontFamily: _family, fontSize: 22, fontWeight: FontWeight.w800,
    height: 1.2, letterSpacing: -0.4, color: AppColors.textMain,
  );

  static const sectionTitle = TextStyle(
    fontFamily: _family, fontSize: 15.5, fontWeight: FontWeight.w700,
    height: 1.2, color: AppColors.textMain,
  );
}