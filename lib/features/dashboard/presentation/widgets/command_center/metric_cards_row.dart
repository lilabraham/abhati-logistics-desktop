// metric_cards_row.dart
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/abhati_card.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/constants/breakpoints.dart';

class _MetricData {
  final String title;
  final String value;
  final String trend;
  final bool isPositive;
  final IconData icon;
  final Color accent;

  const _MetricData({
    required this.title,
    required this.value,
    required this.trend,
    required this.isPositive,
    required this.icon,
    required this.accent,
  });
}

class MetricCardsRow extends StatelessWidget {
  const MetricCardsRow({super.key});

  // metric_cards_row.dart — update _metrics
  static const _metrics = [
    _MetricData(
      title: 'Total Shipments',
      value: '2,845',
      trend: 'Up by 4.8% this week',
      isPositive: true,
      icon: Icons.inventory_2_outlined,
      accent: AppColors.orangeTint1,
    ),
    _MetricData(
      title: 'Pending',
      value: '312',
      trend: 'Up by 2.1% this week',
      isPositive: false,
      icon: Icons.hourglass_empty_rounded,
      accent: AppColors.orangeTint2,
    ),
    _MetricData(
      title: 'In Delivery',
      value: '1,204',
      trend: 'Up by 8.3% this week',
      isPositive: true,
      icon: Icons.local_shipping_outlined,
      accent: AppColors.orangeTint3,
    ),
    _MetricData(
      title: 'Completed',
      value: '1,532',
      trend: 'Down by 1.4% this week',
      isPositive: false,
      icon: Icons.check_circle_outline,
      accent: AppColors.orangeTint1,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppBreakpoints.metricGridWrap) {
          return Column(
            children: [
              for (var row = 0; row < (_metrics.length / 2).ceil(); row++) ...[
                if (row > 0) const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _MetricCard(data: _metrics[row * 2])),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: row * 2 + 1 < _metrics.length
                          ? _MetricCard(data: _metrics[row * 2 + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ],
            ],
          );
        }
        return Row(
          children: List.generate(_metrics.length * 2 - 1, (i) {
            if (i.isOdd) return const SizedBox(width: AppSpacing.md);
            final m = _metrics[i ~/ 2];
            return Expanded(child: _MetricCard(data: m));
          }),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final _MetricData data;
  const _MetricCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final trendColor = data.isPositive
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    return AbhatiCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: data.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(data.icon, size: 14, color: data.accent),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.textMain,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                data.isPositive
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 13,
                color: trendColor,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  data.trend,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: trendColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
