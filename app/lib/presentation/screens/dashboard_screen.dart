// Main Dashboard Screen for AirADB
//
// This file provides the main dashboard layout with sidebar navigation
// and content area.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_dialog.dart';
import '../widgets/common/connection_status_indicator.dart';
import '../widgets/common/step_progress_indicator.dart';
import '../widgets/navigation/sidebar_navigation.dart';
import '../widgets/window/custom_window_chrome.dart';
import '../../core/constants/app_constants.dart';
import '../providers/connection_provider.dart';
import 'devices_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'package:flutter/services.dart';

/// Navigation items
final List<NavigationItem> _navigationItems = [
  const NavigationItem(
    id: 'dashboard',
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard,
  ),
  const NavigationItem(
    id: 'devices',
    label: 'Devices',
    icon: Icons.devices_outlined,
    activeIcon: Icons.devices,
  ),
  const NavigationItem(
    id: 'settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings,
  ),
  const NavigationItem(
    id: 'help',
    label: 'Setup Guide',
    icon: Icons.help_outline,
    activeIcon: Icons.help,
  ),
];

/// Intent for connecting wirelessly
class ConnectIntent extends Intent {
  const ConnectIntent();
}

/// Dashboard screen widget
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedNavId = 'dashboard';
  double _sidebarWidth = 240;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (context, provider, child) {
        return Shortcuts(
          shortcuts: {
            LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyW):
                const ConnectIntent(),
          },
          child: Actions(
            actions: {
              ConnectIntent: CallbackAction<ConnectIntent>(
                onInvoke: (intent) => _handleConnect(context, provider),
              ),
            },
            child: CustomWindowChrome(
              title: AppConstants.appTitle,
              child: _buildLayout(),
            ),
          ),
        );
      },
    );
  }

  void _handleConnect(BuildContext ctx, ConnectionProvider provider) {
    if (provider.isAdbReady &&
        provider.isDeviceConnected &&
        !provider.isConnecting) {
      provider.connectWireless();
    }
  }

  Widget _buildLayout() {
    return Row(
      children: [
        // Sidebar
        _buildSidebar(),
        // Resizable divider
        _buildDivider(),
        // Main content
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: _sidebarWidth,
      decoration: const BoxDecoration(
        gradient: AppColors.sidebarGradient,
        border: Border(right: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),
          // Logo and title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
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
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'AirADB',
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Navigation
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              itemCount: _navigationItems.length,
              itemBuilder: (context, index) {
                final item = _navigationItems[index];
                return _SidebarItem(
                  item: item,
                  isSelected: _selectedNavId == item.id,
                  onTap: () => setState(() => _selectedNavId = item.id),
                );
              },
            ),
          ),
          // Footer
          _buildSidebarFooter(),
        ],
      ),
    );
  }

  Widget _buildSidebarFooter() {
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
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appTitle,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'v${AppConstants.appVersion}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          setState(() {
            _sidebarWidth = (_sidebarWidth + details.delta.dx).clamp(
              180.0,
              400.0,
            );
          });
        },
        child: Container(
          width: 4,
          color: AppColors.surface,
          child: Center(
            child: Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      color: AppColors.primaryBackground,
      child: AnimatedSwitcher(
        duration: AppDurations.normal,
        switchInCurve: AppCurves.standard,
        switchOutCurve: AppCurves.standard,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_selectedNavId),
          child: _buildCurrentView(),
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (_selectedNavId) {
      case 'dashboard':
        return _DashboardView(
          onNavigate: (id) => setState(() => _selectedNavId = id),
        );
      case 'devices':
        return const DevicesScreen();
      case 'settings':
        return const SettingsScreen();
      case 'help':
        return const HelpScreen();
      default:
        return _DashboardView(
          onNavigate: (id) => setState(() => _selectedNavId = id),
        );
    }
  }
}

/// Sidebar item widget
class _SidebarItem extends StatefulWidget {
  final NavigationItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? AppColors.accent.withValues(alpha: 0.2)
                  : (_isHovered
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
            child: Row(
              children: [
                Icon(
                  widget.isSelected
                      ? (widget.item.activeIcon ?? widget.item.icon)
                      : widget.item.icon,
                  color: widget.isSelected
                      ? AppColors.connecting
                      : AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: AppSpacing.md),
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
                  ),
                ),
                AnimatedContainer(
                  duration: AppDurations.fast,
                  curve: AppCurves.standard,
                  width: widget.isSelected ? 4 : (_isHovered ? 2 : 0),
                  height: 20,
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? AppColors.connecting
                        : AppColors.textTertiary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashboard view
class _DashboardView extends StatefulWidget {
  final Function(String) onNavigate;

  const _DashboardView({required this.onNavigate});

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  final ScrollController _logScrollController = ScrollController();

  @override
  void dispose() {
    _logScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_logScrollController.hasClients) {
      _logScrollController.animateTo(
        _logScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (context, provider, child) {
        // Auto-scroll when logs change
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dashboard', style: AppTextStyles.headline),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Manage your wireless ADB connections',
                style: AppTextStyles.bodySecondary,
              ),
              const SizedBox(height: AppSpacing.xl),
              ConnectionStatusIndicator(
                state: provider.connectionState,
                message: provider.statusMessage,
                isAdbReady: provider.isAdbReady,
                isDeviceConnected: provider.isDeviceConnected,
                device: provider.isWirelessConnected
                    ? provider.wirelessDevice
                    : provider.usbDevice,
              ),
              const SizedBox(height: AppSpacing.lg),
              StepProgressIndicator(currentState: provider.connectionState),
              const SizedBox(height: AppSpacing.lg),
              _buildActionSection(context, provider),
              const SizedBox(height: AppSpacing.lg),
              const SizedBox(height: AppSpacing.lg),
              _buildLogSection(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionSection(BuildContext ctx, ConnectionProvider provider) {
    if (provider.isWirelessConnected) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppButton(
            label: AppConstants.btnDisconnect,
            icon: Icons.wifi_off,
            variant: AppButtonVariant.danger,
            isEnabled: !provider.isConnecting,
            isLoading: provider.isConnecting,
            onPressed: () => _handleDisconnect(ctx, provider),
            isFullWidth: true,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.wifi, color: AppColors.success),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Wireless: ${provider.wirelessDevice?.connectionString ?? ""}',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
                AppIconButton(
                  icon: Icons.copy,
                  tooltip: 'Copy IP address',
                  onPressed: () {
                    final ip = provider.wirelessDevice?.ipAddress;
                    if (ip != null) {
                      Clipboard.setData(ClipboardData(text: ip));
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('IP Address copied to clipboard'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        AppButton(
          label: AppConstants.btnConnect,
          icon: Icons.wifi,
          isEnabled: provider.isAdbReady &&
              provider.isDeviceConnected &&
              !provider.isConnecting,
          isLoading: provider.isConnecting,
          onPressed: () => _handleConnect(ctx, provider),
          isFullWidth: true,
        ),
        if (!provider.isAdbReady || !provider.isDeviceConnected) ...[
          const SizedBox(height: AppSpacing.md),
          TextButton.icon(
            onPressed: () => widget.onNavigate('help'),
            icon: const Icon(Icons.help_outline, size: 16),
            label: const Text('New to AirADB? View Setup Guide'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  void _handleDisconnect(BuildContext ctx, ConnectionProvider provider) async {
    final confirmed = await ConfirmationDialog.show(
      context: ctx,
      title: 'Disconnect Device',
      message:
          'Are you sure you want to disconnect the wireless ADB connection?',
      confirmText: 'Disconnect',
      isDanger: true,
    );
    if (confirmed == true) {
      provider.disconnectWireless();
    }
  }

  void _handleConnect(BuildContext ctx, ConnectionProvider provider) {
    if (provider.isAdbReady &&
        provider.isDeviceConnected &&
        !provider.isConnecting) {
      provider.connectWireless();
    }
  }

  Widget _buildLogSection(ConnectionProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const Icon(
                  Icons.terminal,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('Output', style: AppTextStyles.subtitle),
                const Spacer(),
                AppIconButton(
                  icon: Icons.delete_outline,
                  tooltip: 'Clear logs',
                  onPressed: () => provider.clearLog(),
                ),
                AppIconButton(
                  icon: Icons.refresh,
                  tooltip: 'Refresh',
                  onPressed: () => provider.refreshDevices(),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Container(
            height: 200,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: provider.logMessages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.terminal,
                          size: 32,
                          color: AppColors.textTertiary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'No output yet.',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Connect a device to get started.',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textTertiary.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _logScrollController,
                    itemCount: provider.logMessages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          provider.logMessages[index],
                          style: AppTextStyles.monospace.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
