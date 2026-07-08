// lib/shared/widgets/abhati_card.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class AbhatiCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final bool elevated;

  const AbhatiCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: AppRadius.rLg,
        border: Border.all(color: AppColors.border),
        boxShadow: elevated
            ? [BoxShadow(color: AppColors.shadowColor, blurRadius: 12, offset: const Offset(0, 4))]
            : null,
      ),
      child: child,
    );
  }
}