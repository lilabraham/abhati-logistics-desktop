// topbar.dart
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';

const _kTopbarAnimDuration = Duration(milliseconds: 200);

class _TopbarTokens {
  _TopbarTokens._();
  static const double height = 64;
  static const double titleFontSize = 14;
  static const double avatarRadius = 16;
  static const double avatarFontSize = 13;
}

class Topbar extends StatelessWidget {
  final String title;
  const Topbar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _TopbarTokens.height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rXl,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: _kTopbarAnimDuration,
              child: Align(
                key: ValueKey(title),
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(fontSize: _TopbarTokens.titleFontSize, fontWeight: FontWeight.w700, color: AppColors.textMain),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const CircleAvatar(
            radius: _TopbarTokens.avatarRadius,
            backgroundColor: AppColors.darkAccent,
            child: Text('A', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: _TopbarTokens.avatarFontSize)),
          ),
        ],
      ),
    );
  }
}