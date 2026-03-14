// Sidebar Navigation for AirADB
//
// This widget provides a left sidebar navigation panel with hover states,
// active indicators, and smooth animations.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

/// Navigation item data
class NavigationItem {
  final String id;
  final String label;
  final IconData icon;
  final IconData? activeIcon;

  const NavigationItem({
    required this.id,
    required this.label,
    required this.icon,
    this.activeIcon,
  });
}

/// Sidebar navigation widget
class SidebarNavigation extends StatefulWidget {
  /// List of navigation items
  final List<NavigationItem> items;

  /// Currently selected item ID
  final String selectedId;

  /// Callback when item is selected
  final ValueChanged<String> onItemSelected;

  /// Sidebar width
  final double width;

  /// Whether sidebar is collapsed
  final bool isCollapsed;

  const SidebarNavigation({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onItemSelected,
    this.width = 240,
    this.isCollapsed = false,
  });

  @override
  State<SidebarNavigation> createState() => _SidebarNavigationState();
}

class _SidebarNavigationState extends State<SidebarNavigation>
    with SingleTickerProviderStateMixin {
  String? _hoveredId;
  late AnimationController _animationController;
  late Animation<double> _widthAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: AppDurations.slow,
    );
    _widthAnimation = Tween<double>(
      begin: widget.width,
      end: widget.isCollapsed ? 72 : widget.width,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: AppCurves.standard,
      ),
    );
    if (widget.isCollapsed) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(SidebarNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCollapsed != widget.isCollapsed) {
      if (widget.isCollapsed) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _widthAnimation,
      builder: (context, child) {
        return Container(
          width: _widthAnimation.value,
          decoration: BoxDecoration(
            gradient: AppColors.sidebarGradient,
            border: Border(
              right: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              _buildLogo(),
              const SizedBox(height: AppSpacing.lg),
              // Navigation items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    return _NavigationItemWidget(
                      item: item,
                      isSelected: widget.selectedId == item.id,
                      isHovered: _hoveredId == item.id,
                      isCollapsed: widget.isCollapsed,
                      onTap: () => widget.onItemSelected(item.id),
                      onHover: (isHovered) {
                        setState(() {
                          _hoveredId = isHovered ? item.id : null;
                        });
                      },
                    );
                  },
                ),
              ),
              // Footer
              _buildFooter(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          const Divider(color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Image.asset(
                  'assets/images/logo.jpg',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
              if (!widget.isCollapsed) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AirADB',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'v1.0.0',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return AnimatedPadding(
      duration: AppDurations.fast,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isCollapsed ? AppSpacing.md : AppSpacing.lg,
      ),
      child: Row(
        mainAxisAlignment: widget.isCollapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Image.asset(
              'assets/images/logo.jpg',
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          if (!widget.isCollapsed) ...[
            const SizedBox(width: AppSpacing.md),
            Text(
              'AirADB',
              style: AppTextStyles.title.copyWith(
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Individual navigation item widget
class _NavigationItemWidget extends StatefulWidget {
  final NavigationItem item;
  final bool isSelected;
  final bool isHovered;
  final bool isCollapsed;
  final VoidCallback onTap;
  final ValueChanged<bool> onHover;

  const _NavigationItemWidget({
    required this.item,
    required this.isSelected,
    required this.isHovered,
    required this.isCollapsed,
    required this.onTap,
    required this.onHover,
  });

  @override
  State<_NavigationItemWidget> createState() => _NavigationItemWidgetState();
}

class _NavigationItemWidgetState extends State<_NavigationItemWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: MouseRegion(
        onEnter: (_) => widget.onHover(true),
        onExit: (_) => widget.onHover(false),
        child: Focus(
          autofocus: true,
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.enter) {
                widget.onTap();
              }
            },
            child: AnimatedContainer(
              duration: AppDurations.fast,
              curve: AppCurves.standard,
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? AppColors.accent.withValues(alpha: 0.2)
                    : (widget.isHovered
                        ? AppColors.hoverBackground
                        : AppColors.surface),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: widget.isSelected
                    ? Border.all(
                        color: AppColors.accent.withValues(alpha: 0.5),
                        width: 1,
                      )
                    : null,
              ),
              child: Material(
                color: AppColors.surface,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  splashColor: AppColors.accent.withValues(alpha: 0.1),
                  highlightColor: AppColors.accent.withValues(alpha: 0.05),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          widget.isCollapsed ? AppSpacing.sm : AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: widget.isCollapsed
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.start,
                      children: [
                        // Icon
                        AnimatedSwitcher(
                          duration: AppDurations.fast,
                          child: Icon(
                            widget.isSelected
                                ? (widget.item.activeIcon ?? widget.item.icon)
                                : widget.item.icon,
                            key: ValueKey(widget.isSelected),
                            color: widget.isSelected
                                ? AppColors.connecting
                                : AppColors.textSecondary,
                            size: 22,
                          ),
                        ),
                        if (!widget.isCollapsed) ...[
                          const SizedBox(width: AppSpacing.md),
                          // Label
                          Expanded(
                            child: Text(
                              widget.item.label,
                              style: AppTextStyles.body.copyWith(
                                color: widget.isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontWeight: widget.isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Active indicator
                          if (widget.isSelected)
                            Container(
                              width: 4,
                              height: 20,
                              decoration: BoxDecoration(
                                color: AppColors.connecting,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsible sidebar wrapper
class CollapsibleSidebar extends StatefulWidget {
  final Widget sidebar;
  final Widget content;
  final double minSidebarWidth;
  final double maxSidebarWidth;

  const CollapsibleSidebar({
    super.key,
    required this.sidebar,
    required this.content,
    this.minSidebarWidth = 72,
    this.maxSidebarWidth = 300,
  });

  @override
  State<CollapsibleSidebar> createState() => _CollapsibleSidebarState();
}

class _CollapsibleSidebarState extends State<CollapsibleSidebar> {
  double _dividerPosition = 240;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar
        SizedBox(width: _dividerPosition, child: widget.sidebar),
        // Resizable divider
        MouseRegion(
          cursor: SystemMouseCursors.resizeColumn,
          child: GestureDetector(
            onHorizontalDragStart: (_) {
              setState(() => _isDragging = true);
            },
            onHorizontalDragUpdate: (details) {
              setState(() {
                _dividerPosition = (_dividerPosition + details.delta.dx).clamp(
                  widget.minSidebarWidth,
                  widget.maxSidebarWidth,
                );
              });
            },
            onHorizontalDragEnd: (_) {
              setState(() => _isDragging = false);
            },
            child: Container(
              width: 4,
              color: _isDragging ? AppColors.accent : AppColors.surface,
              child: Center(
                child: Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _isDragging ? AppColors.accent : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Content
        Expanded(child: widget.content),
      ],
    );
  }
}
