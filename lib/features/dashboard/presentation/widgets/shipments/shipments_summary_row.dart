import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../shared/widgets/abhati_card.dart';

class _SummaryData {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
  final List<double> sparkline;
  final String trendLabel;
  final bool trendUp;   // arah panah (sesuai data)
  final bool trendGood; // warna semantic (hijau/merah)

  const _SummaryData({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
    required this.sparkline,
    required this.trendLabel,
    required this.trendUp,
    required this.trendGood,
  });
}

class ShipmentsSummaryRow extends StatelessWidget {
  final int total, dispatched, delayed, delivered;
  const ShipmentsSummaryRow({
    super.key,
    required this.total,
    required this.dispatched,
    required this.delayed,
    required this.delivered,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _SummaryData(
        title: 'Shipments',
        value: '$total',
        icon: Icons.inventory_2_outlined,
        accent: AppColors.orangeTint1,
        sparkline: const [4, 5, 5, 6, 7, 8],
        trendLabel: '4.8% From Last Month',
        trendUp: true,
        trendGood: true,
      ),
      _SummaryData(
        title: 'Dispatched',
        value: '$dispatched',
        icon: Icons.send_outlined,
        accent: AppColors.orangeTint2,
        sparkline: const [3, 4, 4, 5, 6, 7],
        trendLabel: '6.2% From Last Month',
        trendUp: true,
        trendGood: true,
      ),
      _SummaryData(
        title: 'Delayed',
        value: '$delayed',
        icon: Icons.hourglass_empty_rounded,
        accent: AppColors.orangeTint3,
        sparkline: const [2, 3, 2, 4, 4, 5],
        trendLabel: '2.1% From Last Month',
        trendUp: true,
        trendGood: false, // naik = buruk → merah, bukan hijau
      ),
      _SummaryData(
        title: 'Delivered',
        value: '$delivered',
        icon: Icons.check_circle_outline,
        accent: AppColors.orangeTint1,
        sparkline: const [5, 6, 6, 7, 8, 9],
        trendLabel: '8.3% From Last Month',
        trendUp: true,
        trendGood: true,
      ),
    ];

    return Row(
      children: List.generate(metrics.length * 2 - 1, (i) {
        if (i.isOdd) return const SizedBox(width: AppSpacing.md);
        final m = metrics[i ~/ 2];
        final trendColor = m.trendGood ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

        return Expanded(
          child: AbhatiCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        m.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.textMuted),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: AppColors.surfaceFeatured, borderRadius: AppRadius.rSm),
                      child: Icon(m.icon, size: 14, color: m.accent),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                LayoutBuilder(
                  builder: (context, cardConstraints) {
                    final showSparkline = cardConstraints.maxWidth >= 90;
                    return Row(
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
                        if (showSparkline) ...[
                          const Spacer(),
                          _Sparkline(data: m.sparkline, color: trendColor),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(m.trendUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 12, color: trendColor),
                      const SizedBox(width: 2),
                      Text(
                        m.trendLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: trendColor, fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _Sparkline extends StatelessWidget {
  final List<double> data;
  final Color color;
  const _Sparkline({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 44, height: 20, child: CustomPaint(painter: _SparklinePainter(data: data, color: color)));
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  _SparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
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

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) => old.data != data || old.color != color;
}