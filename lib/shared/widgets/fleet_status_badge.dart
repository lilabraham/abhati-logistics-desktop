import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../features/dashboard/data/models/fleet_model.dart';

class FleetStatusBadge extends StatelessWidget {
  final FleetStatus status;
  const FleetStatusBadge({super.key, required this.status});

  ({Color bg, Color fg, String label}) get _style => switch (status) {
    FleetStatus.active => (bg: const Color(0xFFECFDF5), fg: const Color(0xFF16A34A), label: 'Active'),
    FleetStatus.maintenance => (bg: const Color(0xFFFEF2F2), fg: const Color(0xFFDC2626), label: 'Maintenance'),
    FleetStatus.standby => (bg: const Color(0xFFFFF7ED), fg: const Color(0xFFF59E0B), label: 'Standby'),
  };

  @override
  Widget build(BuildContext context) {
    final s = _style;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: s.bg, borderRadius: AppRadius.rSm),
        child: Text(s.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: s.fg)),
      ),
    );
  }
}