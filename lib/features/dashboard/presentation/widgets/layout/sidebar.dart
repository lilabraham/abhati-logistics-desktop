// sidebar.dart
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';

const _kSidebarAnimDuration = Duration(milliseconds: 200);

class _SidebarTokens {
  _SidebarTokens._();
  static const double iconSize = 18;
  static const double brandIconBox = 32;
  static const double brandPadding = 20;
  static const double brandSubtitleFontSize = 10.5;
  static const double tileVerticalPadding = 11;
  static const double indicatorWidth = 3;
  static const double indicatorHeight = 18;
  static const double labelFontSize = 13;
}
class MenuItemData {
  final IconData icon;
  final String label;
  const MenuItemData({required this.icon, required this.label});
}

class Sidebar extends StatelessWidget {
  final int activeIndex;
  final List<MenuItemData> items;
  final ValueChanged<int> onSelect;
  final bool collapsed;

  const Sidebar({
    super.key,
    required this.activeIndex,
    required this.items,
    required this.onSelect,
    this.collapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: _kSidebarAnimDuration,
      width: collapsed ? 72 : 260,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rXl,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar.build
          const SizedBox(height: 20),
          _BrandTile(collapsed: collapsed),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: collapsed ? AppSpacing.xs : AppSpacing.md),
              itemCount: items.length,
              itemBuilder: (context, i) => _MenuTile(
                data: items[i],
                isActive: i == activeIndex,
                collapsed: collapsed,
                onTap: () => onSelect(i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandTile extends StatelessWidget {
  final bool collapsed;
  const _BrandTile({required this.collapsed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: collapsed ? AppSpacing.xs : _SidebarTokens.brandPadding, vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Container(
            width: _SidebarTokens.brandIconBox,
            height: _SidebarTokens.brandIconBox,
            decoration: BoxDecoration(color: AppColors.primaryOrange, borderRadius: AppRadius.rMd),
            child: Icon(Icons.hub_rounded, size: _SidebarTokens.iconSize, color: AppColors.white),
          ),
          if (!collapsed) ...[
            const SizedBox(width: AppSpacing.xs),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Abhati', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                  Text('Logistics', style: TextStyle(fontSize: _SidebarTokens.brandSubtitleFontSize, color: AppColors.textMuted)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final MenuItemData data;
  final bool isActive;
  final bool collapsed;
  final VoidCallback onTap;

  const _MenuTile({
    required this.data,
    required this.isActive,
    required this.collapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.rMd,
          hoverColor: AppColors.background,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: _SidebarTokens.tileVerticalPadding),
            child: Row(
              mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                if (!collapsed) ...[
                  AnimatedContainer(
                    duration: _kSidebarAnimDuration,
                    width: _SidebarTokens.indicatorWidth,
                    height: _SidebarTokens.indicatorHeight,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primaryOrange : Colors.transparent,
                      borderRadius: AppRadius.rXs,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Icon(data.icon, size: _SidebarTokens.iconSize, color: isActive ? AppColors.primaryOrange : AppColors.textMuted),
                if (!collapsed) ...[
                  const SizedBox(width: AppSpacing.sm),
                  AnimatedDefaultTextStyle(
                    duration: _kSidebarAnimDuration,
                    style: TextStyle(
                      fontSize: _SidebarTokens.labelFontSize,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                      color: isActive ? AppColors.textMain : AppColors.textMuted,
                    ),
                    child: Text(data.label),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return collapsed ? Tooltip(message: data.label, child: tile) : tile;
  }
}