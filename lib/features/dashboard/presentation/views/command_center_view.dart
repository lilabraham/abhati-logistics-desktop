import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/breakpoints.dart';
import '../widgets/command_center/metric_cards_row.dart';
import '../widgets/command_center/active_shipments_table.dart';
import '../widgets/command_center/quick_actions_grid.dart';
import '../widgets/command_center/fleet_status_list.dart';

class _CCVTokens {
  _CCVTokens._();
  static const int leftFlex = 65;
  static const int rightFlex = 35;
}

class CommandCenterView extends StatelessWidget {
  const CommandCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: AppSpacing.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              const left = Column(
                key: ValueKey('cc_left'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetricCardsRow(),
                  SizedBox(height: AppSpacing.lg),
                  ActiveShipmentsTable(),
                ],
              );
              const right = Column(
                key: ValueKey('cc_right'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QuickActionsGrid(),
                  SizedBox(height: AppSpacing.lg),
                  FleetStatusList(),
                ],
              );
              if (constraints.maxWidth < AppBreakpoints.commandCenterStack) {
                return const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [left, SizedBox(height: AppSpacing.xl), right],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: _CCVTokens.leftFlex, child: left),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(flex: _CCVTokens.rightFlex, child: right),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(children: [
                  TextSpan(text: 'Dashboard / ', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500)),
                  TextSpan(text: 'Command Center', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.primaryOrange)),
                ]),
              ),
            ),
            Flexible(
              child: Text(
                'Updated 2m ago',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}