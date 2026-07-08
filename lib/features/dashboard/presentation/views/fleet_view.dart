import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/abhati_card.dart';
import '../../../../shared/widgets/fleet_status_badge.dart';
import '../../data/models/fleet_model.dart';
import '../widgets/fleet/fleet_summary_row.dart';
import '../../../../shared/widgets/pagination_bar.dart';
import '../../data/repositories/fleet_repository.dart';

enum _FilterTab { all, active, maintenance, standby }

extension on _FilterTab {
  String get label => switch (this) {
    _FilterTab.all => 'All',
    _FilterTab.active => 'Active',
    _FilterTab.maintenance => 'Maintenance',
    _FilterTab.standby => 'Standby',
  };
  FleetStatus? get status => switch (this) {
    _FilterTab.all => null,
    _FilterTab.active => FleetStatus.active,
    _FilterTab.maintenance => FleetStatus.maintenance,
    _FilterTab.standby => FleetStatus.standby,
  };
}

class FleetView extends StatefulWidget {
  const FleetView({super.key});

  @override
  State<FleetView> createState() => _FleetViewState();
}

class _FleetViewState extends State<FleetView> {
  static const _pageSize = 6;

  final FleetRepository _repo = MockFleetRepository();
  List<FleetModel> _all = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  _FilterTab _tab = _FilterTab.all;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _all = await _repo.fetchAll();
    setState(() => _loading = false);
  }

  List<FleetModel> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _all.where((f) {
      final matchesTab = _tab.status == null || f.status == _tab.status;
      final matchesQuery = q.isEmpty ||
          f.vehicleCode.toLowerCase().contains(q) ||
          f.driverName.toLowerCase().contains(q);
      return matchesTab && matchesQuery;
    }).toList();
  }

  List<FleetModel> get _pageItems {
    final f = _filtered;
    final start = _page * _pageSize;
    if (start >= f.length) return [];
    return f.sublist(start, (start + _pageSize).clamp(0, f.length));
  }

  int get _pageCount => (_filtered.length / _pageSize).ceil().clamp(1, 999);

  void _setTab(_FilterTab t) =>
      setState(() {
        _tab = t;
        _page = 0;
      });

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: AppSpacing.lg),
          FleetSummaryRow(
            total: _all.length,
            active: _all
                .where((f) => f.status == FleetStatus.active)
                .length,
            maintenance: _all
                .where((f) => f.status == FleetStatus.maintenance)
                .length,
            standby: _all
                .where((f) => f.status == FleetStatus.standby)
                .length,
          ),
          const SizedBox(height: AppSpacing.md),
          AbhatiCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _filterToolbar(),
                _tableHeader(),
                if (_pageItems.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: Text(
                        'No vehicles found', style: AppTypography.bodyMuted)),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _pageItems.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1,
                        color: AppColors.border.withValues(alpha: 0.6)),
                    itemBuilder: (_, i) => _FleetRow(data: _pageItems[i]),
                  ),
                _pagination(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: RichText(
            text: TextSpan(children: [
              TextSpan(text: 'Dashboard / ',
                  style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w500)),
              TextSpan(text: 'Fleet & Drivers',
                  style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryOrange)),
            ]),
          ),
        ),
        FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Vehicle'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryOrange,
            textStyle: AppTypography.button,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
          ),
        ),
      ],
    );
  }

  Widget _filterToolbar() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Row(
            children: _FilterTab.values.map((t) {
              final active = t == _tab;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: InkWell(
                  borderRadius: AppRadius.rPill,
                  onTap: () => _setTab(t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                    decoration: BoxDecoration(
                      color: active ? AppColors.primaryOrange : Colors
                          .transparent,
                      borderRadius: AppRadius.rPill,
                      border: active ? null : Border.all(
                          color: AppColors.border),
                    ),
                    child: Text(t.label, style: AppTypography.button.copyWith(
                        color: active ? AppColors.white : AppColors.textMuted)),
                  ),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          SizedBox(
            width: 220,
            height: 38,
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() => _page = 0),
              style: AppTypography.body,
              decoration: InputDecoration(
                hintText: 'Search vehicle/driver...',
                hintStyle: AppTypography.caption,
                prefixIcon: const Icon(
                    Icons.search, size: 17, color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(borderRadius: AppRadius.rMd,
                    borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: AppRadius.rMd,
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: AppRadius.rMd,
                    borderSide: const BorderSide(
                        color: AppColors.focusRing, width: 1.5)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('VEHICLE', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 3, child: Text('DRIVER', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 3, child: Text('ROUTE', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: Text('STATUS', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              flex: 2, child: Text('LAST UPDATE', style: AppTypography.label)),
        ],
      ),
    );
  }

  Widget _pagination() {
    return PaginationBar(
      currentPage: _page,
      pageCount: _pageCount,
      itemsShowingStart: _pageItems.isEmpty ? 0 : _page * _pageSize + 1,
      itemsShowingEnd: _page * _pageSize + _pageItems.length,
      totalItems: _filtered.length,
      onPageChanged: (p) => setState(() => _page = p),
    );
  }
}

class _FleetRow extends StatefulWidget {
  final FleetModel data;
  const _FleetRow({required this.data});

  @override
  State<_FleetRow> createState() => _FleetRowState();
}

class _FleetRowState extends State<_FleetRow> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.data;
    final minutesAgo = DateTime.now().difference(f.updatedAt).inMinutes;
    final lastUpdateStr = minutesAgo < 60 ? '${minutesAgo}m ago' : '${(minutesAgo / 60).floor()}h ago';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _hovering ? AppColors.surfaceFeatured : AppColors.surfaceFeatured.withValues(alpha: 0),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.vehicleCode, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                  Text(f.vehicleType, style: AppTypography.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 3, child: Text(f.driverName, style: AppTypography.body)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 3, child: Text(f.route, style: AppTypography.body, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 2, child: FleetStatusBadge(status: f.status)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 2, child: Text(lastUpdateStr, style: AppTypography.caption)),
          ],
        ),
      ),
    );
  }
}