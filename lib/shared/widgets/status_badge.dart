import 'package:flutter/material.dart';
import '../../features/dashboard/data/models/shipment_model.dart';

class StatusBadge extends StatelessWidget {
  final ShipmentStatus status;
  const StatusBadge({super.key, required this.status});

  ({String label, Color color}) get _config => switch (status) {
    ShipmentStatus.shipped => (label: 'Shipped', color: const Color(0xFF6366F1)),
    ShipmentStatus.inTransit => (label: 'In Transit', color: const Color(0xFF9333EA)),
    ShipmentStatus.delayed => (label: 'Delayed', color: const Color(0xFFF59E0B)),
    ShipmentStatus.outOfDelivery => (label: 'Out of Delivery', color: const Color(0xFF0891B2)),
    ShipmentStatus.delivered => (label: 'Delivered', color: const Color(0xFF16A34A)),
    ShipmentStatus.cancelled => (label: 'Cancelled', color: const Color(0xFFDC2626)),
  };

  @override
  Widget build(BuildContext context) {
    final c = _config;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: c.color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              c.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.color),
            ),
          ),
        ],
      ),
    );
  }
}