// dashboard_page.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/layout/sidebar.dart';
import '../widgets/layout/topbar.dart';
import 'command_center_view.dart';
import 'shipments_view.dart';
import 'fleet_view.dart';
import 'analytics_view.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _activeIndex = 0;

  static const _menuItems = [
    MenuItemData(icon: Icons.dashboard_rounded, label: 'Command Center'),
    MenuItemData(icon: Icons.local_shipping_rounded, label: 'Shipments'),
    MenuItemData(
      icon: Icons.directions_bus_filled_rounded,
      label: 'Fleet & Drivers',
    ),
    MenuItemData(icon: Icons.bar_chart_rounded, label: 'Analytics'),
  ];

  final List<Widget> _views = const [
    CommandCenterView(),
    ShipmentsView(),
    FleetView(),
    AnalyticsView(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final collapsed = constraints.maxWidth < AppBreakpoints.sidebarCollapse;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Sidebar(
                  activeIndex: _activeIndex,
                  items: _menuItems,
                  collapsed: collapsed,
                  onSelect: (i) => setState(() => _activeIndex = i),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Topbar(title: _menuItems[_activeIndex].label),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: AppRadius.rXl,
                      child: _FadeIndexedStack(index: _activeIndex, children: _views),
                    ),
                  ),
                ],
              ),
            ),
],
);
},
),
),
    );
  }
}
class _FadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  const _FadeIndexedStack({required this.index, required this.children});

  @override
  State<_FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<_FadeIndexedStack> {
  double _opacity = 1;
  int _gen = 0;

  @override
  void didUpdateWidget(covariant _FadeIndexedStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      final gen = ++_gen;
      setState(() => _opacity = 0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && gen == _gen) setState(() => _opacity = 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: _opacity,
      child: IndexedStack(index: widget.index, children: widget.children),
    );
  }
}
