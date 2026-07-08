import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Shared pagination control — extracted from FleetView/ShipmentsView
/// duplicated pattern. Displays "Showing X-Y of Z" + page arrows/numbers.
class PaginationBar extends StatelessWidget {
  final int currentPage; // 0-indexed
  final int pageCount;
  final int itemsShowingStart; // 1-indexed, 0 if empty
  final int itemsShowingEnd;
  final int totalItems;
  final ValueChanged<int> onPageChanged;
  final int edgeCount;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.itemsShowingStart,
    required this.itemsShowingEnd,
    required this.totalItems,
    required this.onPageChanged,
    this.edgeCount = 4,
  });

  List<int?> _visiblePages() {
    if (pageCount <= edgeCount + 1) {
      return List.generate(pageCount, (i) => i);
    }
    final pages = <int>{
      for (var i = 0; i < edgeCount; i++) i,
      pageCount - 1,
      currentPage,
      if (currentPage > 0) currentPage - 1,
      if (currentPage < pageCount - 1) currentPage + 1,
    }.toList()
      ..sort();
    final result = <int?>[];
    for (var i = 0; i < pages.length; i++) {
      if (i > 0 && pages[i] - pages[i - 1] > 1) result.add(null);
      result.add(pages[i]);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Showing $itemsShowingStart-$itemsShowingEnd of $totalItems',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: false,
              child: Row(
                children: [
                  _arrow(Icons.chevron_left, currentPage > 0,
                          () => onPageChanged(currentPage - 1)),
                  ..._visiblePages()
                      .map((p) => p == null ? _ellipsis() : _pageNumber(p)),
                  _arrow(Icons.chevron_right, currentPage < pageCount - 1,
                          () => onPageChanged(currentPage + 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, bool enabled, VoidCallback onTap) => IconButton(
    onPressed: enabled ? onTap : null,
    icon: Icon(icon, size: 18),
    color: AppColors.textMuted,
    splashRadius: 18,
  );

  Widget _pageNumber(int i) {
    final active = i == currentPage;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: AppRadius.rSm,
        onTap: () => onPageChanged(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primaryOrange : Colors.transparent,
            borderRadius: AppRadius.rSm,
          ),
          child: Text(
            '${i + 1}',
            style: AppTypography.button
                .copyWith(color: active ? AppColors.white : AppColors.textMain),
          ),
        ),
      ),
    );
  }

  Widget _ellipsis() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text('...', style: AppTypography.caption),
  );
}