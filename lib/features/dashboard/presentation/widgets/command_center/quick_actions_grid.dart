//quick_action_grid
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';

class _ActionData {
  final IconData icon;
  final String label;
  const _ActionData({required this.icon, required this.label});
}

class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  static const _actions = [
    _ActionData(icon: Icons.note_add_outlined, label: 'Create Manifest'),
    _ActionData(icon: Icons.person_add_alt_outlined, label: 'Assign Driver'),
    _ActionData(icon: Icons.map_outlined, label: 'Route Map'),
    _ActionData(icon: Icons.download_outlined, label: 'Export Report'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rXl,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Actions', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.4,
            ),
            itemBuilder: (context, i) => _ActionButton(data: _actions[i])
                .animate(delay: Duration(milliseconds: i * 70))
                .fadeIn(duration: 320.ms, curve: Curves.easeOut)
                .scaleXY(begin: 0.94, end: 1, duration: 320.ms, curve: Curves.easeOut),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final _ActionData data;
  const _ActionButton({required this.data});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(AppRadius.lg),
        hoverColor: AppColors.primaryOrange.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(data.icon, size: 22, color: AppColors.primaryOrange.withValues(alpha: 0.85)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                data.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textMain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}