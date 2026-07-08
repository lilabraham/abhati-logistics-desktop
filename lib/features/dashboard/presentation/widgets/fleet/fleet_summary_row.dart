// fleet_summary_row.dart
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../shared/widgets/abhati_card.dart';

class _SummaryData {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
  final List<double> sparkline;
  final String trendLabel;
  final bool trendGood;
  const _SummaryData({required this.title, required this.value, required this.icon, required this.accent, required this.sparkline, required this.trendLabel, required this.trendGood});
}

class FleetSummaryRow extends StatelessWidget {
  final int total, active, maintenance, standby;
  const FleetSummaryRow({super.key, required this.total, required this.active, required this.maintenance, required this.standby});

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _SummaryData(title: 'Total Fleet', value: '$total', icon: Icons.local_shipping_outlined, accent: AppColors.orangeTint1, sparkline: const [4, 5, 5, 6, 6, 7], trendLabel: '2 new this month', trendGood: true),
      _SummaryData(title: 'Active', value: '$active', icon: Icons.check_circle_outline, accent: const Color(0xFF16A34A), sparkline: const [3, 4, 5, 5, 6, 6], trendLabel: '5.4% utilization up', trendGood: true),
      _SummaryData(title: 'Maintenance', value: '$maintenance', icon: Icons.build_outlined, accent: const Color(0xFFDC2626), sparkline: const [1, 2, 1, 2, 2, 2], trendLabel: 'avg 3 days downtime', trendGood: false),
      _SummaryData(title: 'Standby', value: '$standby', icon: Icons.pause_circle_outline, accent: const Color(0xFFF59E0B), sparkline: const [2, 2, 3, 2, 3, 2], trendLabel: 'idle capacity', trendGood: false),
    ];

    return Row(
      children: List.generate(metrics.length * 2 - 1, (i) {
        if (i.isOdd) return const SizedBox(width: AppSpacing.md);
        final m = metrics[i ~/ 2];
        final trendColor = m.trendGood ? const Color(0xFF16A34A) : AppColors.textMuted;
        return Expanded(
          child: AbhatiCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(m.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: AppColors.surfaceFeatured, borderRadius: AppRadius.rSm),
                      child: Icon(m.icon, size: 14, color: m.accent),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        m.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textMain, height: 1.0),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(width: 44, height: 20, child: CustomPaint(painter: _SparkPainter(m.sparkline, trendColor))),
                  ],
                ),
                const SizedBox(height: 4),
                Text(m.trendLabel, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: trendColor), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> data;
  final Color color;
  _SparkPainter(this.data, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final minV = data.reduce((a, b) => a < b ? a : b);
    final maxV = data.reduce((a, b) => a > b ? a : b);
    final range = (maxV - minV) == 0 ? 1 : (maxV - minV);
    final stepX = size.width / (data.length - 1);
    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - ((data[i] - minV) / range) * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, Paint()..color = color..strokeWidth = 1.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) => old.data != data || old.color != color;
}