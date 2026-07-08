import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../data/models/fleet_model.dart';
import '../../../data/repositories/fleet_repository.dart';

class FleetStatusList extends StatefulWidget {
  const FleetStatusList({super.key});

  @override
  State<FleetStatusList> createState() => _FleetStatusListState();
}

class _FleetStatusListState extends State<FleetStatusList> {
  final FleetRepository _repo = MockFleetRepository();
  List<FleetModel> _topFleet = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await _repo.fetchAll();
    all.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    setState(() {
      _topFleet = all.take(4).toList();
      _loading = false;
    });
  }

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
          const Text('Live Fleet Status', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            Column(
              children: List.generate(
                _topFleet.length,
                    (i) => _FleetTile(data: _topFleet[i])
                    .animate(delay: Duration(milliseconds: i * 70))
                    .fadeIn(duration: 320.ms, curve: Curves.easeOut)
                    .slideX(begin: 0.05, end: 0, duration: 320.ms, curve: Curves.easeOut),
              ),
            ),
        ],
      ),
    );
  }
}

class _FleetTile extends StatelessWidget {
  final FleetModel data;
  const _FleetTile({required this.data});

  Color get _dotColor => switch (data.status) {
    FleetStatus.active => const Color(0xFF16A34A),
    FleetStatus.maintenance => const Color(0xFFDC2626),
    FleetStatus.standby => const Color(0xFFF59E0B),
  };

  String get _statusLabel => switch (data.status) {
    FleetStatus.active => 'On Route',
    FleetStatus.maintenance => 'Maintenance',
    FleetStatus.standby => 'Standby',
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(AppRadius.lg),
        hoverColor: AppColors.background,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.local_shipping_outlined, size: 17, color: AppColors.textMuted),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.vehicleCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMain),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: _dotColor, shape: BoxShape.circle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}