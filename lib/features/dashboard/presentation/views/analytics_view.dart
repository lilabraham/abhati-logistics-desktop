import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Analytics Module - Under Construction 🚧',
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textMuted),
      ),
    );
  }
}