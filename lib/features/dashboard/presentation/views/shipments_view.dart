import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/abhati_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/models/shipment_model.dart';
import '../widgets/shipments/shipment_detail_modal.dart';
import '../widgets/shipments/shipments_summary_row.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/pagination_bar.dart';
import '../../data/repositories/shipment_repository.dart';

enum _FilterTab { all, shipped, inTransit, delayed, outOfDelivery }

extension on _FilterTab {
  String get label => switch (this) {
    _FilterTab.all => 'All',
    _FilterTab.shipped => 'Shipped',
    _FilterTab.inTransit => 'In Transit',
    _FilterTab.delayed => 'Delayed',
    _FilterTab.outOfDelivery => 'Out of Delivery',
  };

  ShipmentStatus? get status => switch (this) {
    _FilterTab.all => null,
    _FilterTab.shipped => ShipmentStatus.shipped,
    _FilterTab.inTransit => ShipmentStatus.inTransit,
    _FilterTab.delayed => ShipmentStatus.delayed,
    _FilterTab.outOfDelivery => ShipmentStatus.outOfDelivery,
  };
}

class ShipmentsView extends StatefulWidget {
  const ShipmentsView({super.key});

  @override
  State<ShipmentsView> createState() => _ShipmentsViewState();
}

class _ShipmentsViewState extends State<ShipmentsView> {
  static const _pageSize = 6;
  static const _headerCompactBreakpoint = 640.0;
  static const _toolbarCompactBreakpoint = 700.0;
  static const _tableCardBreakpoint = 764.0;

  final ShipmentRepository _repo = MockShipmentRepository();
  List<ShipmentModel> _all = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final _selected = <String>{};

  _FilterTab _tab = _FilterTab.all;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await _repo.fetchAll();
    if (!mounted) return;
    setState(() {
      _all = data;
      _loading = false;
    });
  }

  List<ShipmentModel> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _all.where((s) {
      final matchesTab = _tab.status == null || s.status == _tab.status;
      final matchesQuery = q.isEmpty || s.trackingId.toLowerCase().contains(q) || s.customerName.toLowerCase().contains(q);
      return matchesTab && matchesQuery;
    }).toList();
  }

  List<ShipmentModel> get _pageItems {
    final f = _filtered;
    final start = _page * _pageSize;
    if (start >= f.length) return [];
    return f.sublist(start, (start + _pageSize).clamp(0, f.length));
  }

  int get _pageCount => (_filtered.length / _pageSize).ceil().clamp(1, 999);

  void _setTab(_FilterTab t) => setState(() {
    _tab = t;
    _page = 0;
  });

  void _confirmDelete(ShipmentModel s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rLg),
        title: const Text('Delete shipment?'),
        content: Text('${s.trackingId} will be permanently removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                // Future(...) aman dipakai walau _repo.delete() masih void
                // sekarang atau sudah Future<void> saat API real terpasang.
                await Future(() => _repo.delete(s.id));
                if (!mounted) return;
                setState(() {
                  _all.removeWhere((e) => e.id == s.id);
                  _selected.remove(s.id);
                  if (_page > 0 && _page * _pageSize >= _filtered.length) _page--;
                });
                navigator.pop();
              } catch (e) {
                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(content: Text('Gagal menghapus shipment: $e')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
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
          ShipmentsSummaryRow(
            total: _all.length,
            dispatched: _all.where((s) => s.status == ShipmentStatus.shipped || s.status == ShipmentStatus.inTransit).length,
            delayed: _all.where((s) => s.status == ShipmentStatus.delayed).length,
            delivered: _all.where((s) => s.status == ShipmentStatus.delivered).length,
          ),
          const SizedBox(height: AppSpacing.md),
          AbhatiCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _filterToolbar(),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < _tableCardBreakpoint;

                    if (_pageItems.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: Text(
                            'No shipments found', style: AppTypography.bodyMuted)),
                      );
                    }

                    if (compact) {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 380,
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisExtent: 310,
                        ),
                        itemCount: _pageItems.length,
                        itemBuilder: (_, i) {
                          final s = _pageItems[i];
                          return _ShipmentCard(
                            shipment: s,
                            checked: _selected.contains(s.id),
                            onCheck: (v) => setState(() => v! ? _selected.add(s.id) : _selected.remove(s.id)),
                            onView: () => ShipmentDetailModal.show(context, s),
                            onDelete: () => _confirmDelete(s),
                          );
                        },
                      );
                    }

                    return Column(
                      children: [
                        _tableHeader(),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _pageItems.length,
                          separatorBuilder: (_, __) =>
                              Divider(height: 1,
                                  color: AppColors.border.withValues(alpha: 0.6)),
                          itemBuilder: (_, i) {
                            final s = _pageItems[i];
                            return _ShipmentRow(
                              shipment: s,
                              checked: _selected.contains(s.id),
                              onCheck: (v) => setState(() => v! ? _selected.add(s.id) : _selected.remove(s.id)),
                              onView: () => ShipmentDetailModal.show(context, s),
                              onDelete: () => _confirmDelete(s),
                            );
                          },
                        ),
                      ],
                    );
                  },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < _headerCompactBreakpoint;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(children: [
                  TextSpan(text: 'Dashboard / ', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500)),
                  TextSpan(text: 'Shipments', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.primaryOrange)),
                ]),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _headerAction(
              compact: compact,
              icon: Icons.download_outlined,
              label: 'Export CSV',
              filled: false,
              onPressed: () {},
            ),
            const SizedBox(width: AppSpacing.xs),
            _headerAction(
              compact: compact,
              icon: Icons.add,
              label: 'Add Shipment',
              filled: true,
              onPressed: () {},
            ),
          ],
        );
      },
    );
  }

  Widget _headerAction({
    required bool compact,
    required IconData icon,
    required String label,
    required bool filled,
    required VoidCallback onPressed,
  }) {
    if (compact) {
      return Tooltip(
        message: label,
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: filled ? AppColors.primaryOrange : Colors.transparent,
            foregroundColor: filled ? AppColors.white : AppColors.textMain,
            side: filled ? null : const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
          ),
        ),
      );
    }
    return filled
        ? FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryOrange,
        textStyle: AppTypography.button,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
      ),
    )
        : OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textMain,
        textStyle: AppTypography.button,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
      ),
    );
  }

  Widget _filterToolbar() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < _toolbarCompactBreakpoint;

          final tabs = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _FilterTab.values.map((t) {
                final active = t == _tab;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: AppRadius.rPill,
                    onTap: () => _setTab(t),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primaryOrange : Colors.transparent,
                        borderRadius: AppRadius.rPill,
                        border: active ? null : Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        t.label,
                        style: AppTypography.button.copyWith(color: active ? AppColors.white : AppColors.textMuted),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );

          final search = ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 160,
              maxWidth: compact ? double.infinity : 260,
            ),
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                onChanged: (_) => setState(() => _page = 0),
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: 'Search logs...',
                  hintStyle: AppTypography.caption,
                  prefixIcon: const Icon(Icons.search, size: 17, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(borderRadius: AppRadius.rMd, borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: AppRadius.rMd, borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: AppRadius.rMd, borderSide: const BorderSide(color: AppColors.focusRing, width: 1.5)),
                ),
              ),
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tabs,
                const SizedBox(height: AppSpacing.sm),
                search,
              ],
            );
          }

          return Row(
            children: [
              Flexible(child: tabs),
              const SizedBox(width: AppSpacing.md),
              search,
            ],
          );
        },
      ),
    );
  }

  Widget _tableHeader() {
    final allChecked = _pageItems.isNotEmpty && _pageItems.every((s) => _selected.contains(s.id));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 28,
            child: Checkbox(
              value: allChecked,
              activeColor: AppColors.primaryOrange,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.rXs),
              side: const BorderSide(width: 1.3, color: AppColors.border),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (v) => setState(() {
                if (v == true) {
                  _selected.addAll(_pageItems.map((s) => s.id));
                } else {
                  _selected.removeWhere((id) => _pageItems.any((s) => s.id == id));
                }
              }),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: Text('TRACKING ID', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 3, child: Text('CUSTOMER', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: Text('PICKUP', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: Text('DEPARTURE', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: Text('ARRIVAL', style: AppTypography.label)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: Text('STATUS', style: AppTypography.label)),
          const SizedBox(width: 96),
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

class _ShipmentRow extends StatefulWidget {
  final ShipmentModel shipment;
  final bool checked;
  final ValueChanged<bool?> onCheck;
  final VoidCallback onView;
  final VoidCallback onDelete;

  const _ShipmentRow({
    required this.shipment,
    required this.checked,
    required this.onCheck,
    required this.onView,
    required this.onDelete,
  });

  @override
  State<_ShipmentRow> createState() => _ShipmentRowState();
}

class _ShipmentRowState extends State<_ShipmentRow> {
  bool _hovering = false;

  Widget _rowAction({required IconData icon, required Color color, required VoidCallback onTap}) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      color: color,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      style: IconButton.styleFrom(overlayColor: Colors.transparent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shipment = widget.shipment;
    final dateStr = DateFormatter.short(shipment.date);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _hovering ? AppColors.surfaceFeatured : AppColors.surfaceFeatured.withValues(alpha: 0),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              child: Checkbox(
                value: widget.checked,
                activeColor: AppColors.primaryOrange,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.rXs),
                side: const BorderSide(width: 1.3, color: AppColors.border),
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: widget.onCheck,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 2, child: Text(shipment.trackingId, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700))),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shipment.customerName, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(shipment.customerEmail, style: AppTypography.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Tooltip(
                    message: shipment.pickup,
                    child: Text(shipment.pickup, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body),
                  ),
                  const SizedBox(height: 2),
                  Text(dateStr, style: AppTypography.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: Tooltip(
                message: shipment.departurePort,
                child: Text(shipment.departurePort, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: Tooltip(
                message: shipment.arrivalPort,
                child: Text(shipment.arrivalPort, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 2, child: StatusBadge(status: shipment.status)),
            SizedBox(
              width: 96,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: _hovering ? 1 : 0.35,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _rowAction(icon: Icons.visibility_outlined, color: AppColors.textMuted, onTap: widget.onView),
                    _rowAction(icon: Icons.edit_outlined, color: AppColors.textMuted, onTap: widget.onView),
                    _rowAction(icon: Icons.delete_outline, color: const Color(0xFFDC2626), onTap: widget.onDelete),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShipmentCard extends StatelessWidget {
  final ShipmentModel shipment;
  final bool checked;
  final ValueChanged<bool?> onCheck;
  final VoidCallback onView;
  final VoidCallback onDelete;

  const _ShipmentCard({
    required this.shipment,
    required this.checked,
    required this.onCheck,
    required this.onView,
    required this.onDelete,
  });

  Widget _field(String label, String value) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.label),
          const SizedBox(height: 2),
          Text(value, style: AppTypography.body, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormatter.short(shipment.date);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.rMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Checkbox(
                  value: checked,
                  activeColor: AppColors.primaryOrange,
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.rXs),
                  side: const BorderSide(width: 1.3, color: AppColors.border),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: onCheck,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  shipment.trackingId,
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: onView,
                icon: const Icon(Icons.visibility_outlined, size: 16),
                color: AppColors.textMuted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
              IconButton(
                onPressed: onView,
                icon: const Icon(Icons.edit_outlined, size: 16),
                color: AppColors.textMuted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 16),
                color: const Color(0xFFDC2626),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(shipment.customerName, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(shipment.customerEmail, style: AppTypography.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.xs),
          StatusBadge(status: shipment.status),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              _field('PICKUP', '${shipment.pickup} · $dateStr'),
              _field('DEPARTURE', shipment.departurePort),
              _field('ARRIVAL', shipment.arrivalPort),
            ],
          ),
        ],
      ),
    );
  }
}