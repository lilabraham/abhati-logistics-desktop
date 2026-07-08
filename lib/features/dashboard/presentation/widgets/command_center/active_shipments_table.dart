// active_shipments_table
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../shared/widgets/status_badge.dart';
import '../../../data/models/shipment_model.dart';

class _ShipmentRow {
  final String trackingId;
  final String destination;
  final ShipmentStatus status;
  final String driver;

  const _ShipmentRow({
    required this.trackingId,
    required this.destination,
    required this.status,
    required this.driver,
  });
}

class _TableTokens {
  _TableTokens._();
  static const double headerTopPadding = 22;
  static const double tileHorizontalPadding = 24;
  static const double tileVerticalPadding = 14;
  static const double viewAllFontSize = 12.5;
  static const double headerFontSize = 11.5;
  static const double bottomGap = 8;
}

class ActiveShipmentsTable extends StatelessWidget {
  const ActiveShipmentsTable({super.key});
  static const _rows = [
    _ShipmentRow(trackingId: 'ABH-90231', destination: 'Bandung, ID', status: ShipmentStatus.inTransit, driver: 'Rizki Putra'),
    _ShipmentRow(trackingId: 'ABH-90244', destination: 'Semarang, ID', status: ShipmentStatus.shipped, driver: 'Andi Wijaya'),
    _ShipmentRow(trackingId: 'ABH-90257', destination: 'Surabaya, ID', status: ShipmentStatus.delivered, driver: 'Budi Santoso'),
    _ShipmentRow(trackingId: 'ABH-90268', destination: 'Yogyakarta, ID', status: ShipmentStatus.inTransit, driver: 'Citra Dewi'),
    _ShipmentRow(trackingId: 'ABH-90279', destination: 'Jakarta, ID', status: ShipmentStatus.shipped, driver: 'Fajar Nugroho'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rXl,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, _TableTokens.headerTopPadding, AppSpacing.lg, AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active Shipments',
                  style: AppTypography.sectionTitle,
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryOrange,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: _TableTokens.viewAllFontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _TableHeader(),
          ClipRRect(
            borderRadius: BorderRadius.only(
              bottomLeft: AppRadius.rXl.bottomLeft,
              bottomRight: AppRadius.rXl.bottomRight,
            ),
            child: Column(
              children: List.generate(
                _rows.length,
                (i) => _ShipmentTile(data: _rows[i])
                    .animate(delay: Duration(milliseconds: i * 60))
                    .fadeIn(duration: 320.ms, curve: Curves.easeOut),
              ),
            ),
          ),
          const SizedBox(height: _TableTokens.bottomGap),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: _TableTokens.headerFontSize,
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    );
    return const Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
      child: Row(
        children: [
          Expanded(flex: 25, child: Text('TRACKING ID', style: style)),
          Expanded(flex: 30, child: Text('DESTINATION', style: style)),
          Expanded(flex: 22, child: Text('STATUS', style: style)),
          Expanded(flex: 23, child: Text('DRIVER', style: style)),
        ],
      ),
    );
  }
}

class _ShipmentTile extends StatelessWidget {
  final _ShipmentRow data;
  const _ShipmentTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        hoverColor: AppColors.background,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _TableTokens.tileHorizontalPadding, vertical: _TableTokens.tileVerticalPadding),
          child: Row(
            children: [
              Expanded(
                flex: 25,
                child: Text(
                  data.trackingId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMain,
                  ),
                ),
              ),
              Expanded(
                flex: 30,
                child: Text(
                  data.destination,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                flex: 22,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: StatusBadge(status: data.status),
                  ),
                ),
              ),
              Expanded(
                flex: 23,
                child: Text(
                  data.driver,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

