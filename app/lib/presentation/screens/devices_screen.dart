// Devices Screen for AirADB
//
// This screen displays all connected devices and allows users to manage them.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/device_info.dart';
import '../providers/connection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';

/// Screen for managing multiple connected devices
class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  String? _selectedDeviceSerial;

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (context, provider, child) {
        final deviceList = provider.deviceList;
        final allDevices = [
          ...deviceList.usbDevices,
          ...deviceList.wirelessDevices,
        ];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text('Devices', style: AppTextStyles.headline),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Manage your connected Android devices',
                style: AppTextStyles.bodySecondary,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Refresh button
              Row(
                children: [
                  AppButton(
                    label: 'Refresh',
                    icon: Icons.refresh,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => provider.refreshDevices(),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    '${allDevices.length} device(s) connected',
                    style: AppTextStyles.bodySecondary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Device list
              if (allDevices.isEmpty)
                _buildEmptyState()
              else
                _buildDeviceList(allDevices, provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.devices_other, size: 64, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.md),
            Text('No devices connected', style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Connect your Android device via USB or WiFi to see it here',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceList(
    List<DeviceInfo> devices,
    ConnectionProvider provider,
  ) {
    return Column(
      children: devices.map((device) {
        final isSelected = _selectedDeviceSerial == device.serial;

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _DeviceCard(
            device: device,
            isSelected: isSelected,
            onTap: () {
              setState(() {
                _selectedDeviceSerial = isSelected ? null : device.serial;
              });
            },
            onConnect: device.isUsb
                ? () => _showWirelessConnectDialog(device, provider)
                : null,
            onDisconnect:
                device.isWireless ? () => provider.disconnectWireless() : null,
          ),
        );
      }).toList(),
    );
  }

  void _showWirelessConnectDialog(
    DeviceInfo device,
    ConnectionProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Connect Wirelessly', style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect to device "${device.serial}" wirelessly?',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'This will enable TCP/IP mode and establish a wireless connection.',
              style: AppTextStyles.bodySecondary,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.connectWireless();
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}

/// Individual device card widget
class _DeviceCard extends StatefulWidget {
  final DeviceInfo device;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onConnect;
  final VoidCallback? onDisconnect;

  const _DeviceCard({
    required this.device,
    required this.isSelected,
    required this.onTap,
    this.onConnect,
    this.onDisconnect,
  });

  @override
  State<_DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<_DeviceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        decoration: BoxDecoration(
          color: widget.isSelected
              ? AppColors.accent.withValues(alpha: 0.1)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: widget.isSelected
                ? AppColors.accent
                : (_isHovered
                    ? AppColors.accent.withValues(alpha: 0.5)
                    : AppColors.border),
            width: widget.isSelected ? 2 : 1,
          ),
          boxShadow: widget.isSelected || _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(
                      alpha: widget.isSelected ? 0.3 : 0.15,
                    ),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : AppShadows.card,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  // Device icon
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: _getStatusColor().withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      _getDeviceIcon(),
                      color: _getStatusColor(),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Device info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.device.displayName,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            _buildStatusChip(),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              widget.device.serial,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  if (widget.device.isUsb && widget.onConnect != null)
                    AppButton(
                      label: 'Connect',
                      icon: Icons.wifi,
                      size: AppButtonSize.small,
                      onPressed: widget.onConnect,
                    ),
                  if (widget.device.isWireless && widget.onDisconnect != null)
                    AppButton(
                      label: 'Disconnect',
                      icon: Icons.wifi_off,
                      variant: AppButtonVariant.danger,
                      size: AppButtonSize.small,
                      onPressed: widget.onDisconnect,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    final color = _getStatusColor();
    final connectionType = widget.device.isUsb ? 'USB' : 'Wireless';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            connectionType,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            widget.device.status.name.toUpperCase(),
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDeviceIcon() {
    if (widget.device.isUsb) {
      return Icons.usb;
    } else {
      return Icons.wifi;
    }
  }

  Color _getStatusColor() {
    final statusName = widget.device.status.name;
    if (statusName == 'device') {
      return AppColors.success;
    } else if (statusName == 'offline') {
      return AppColors.warning;
    } else if (statusName == 'unauthorized') {
      return AppColors.error;
    }
    return AppColors.textTertiary;
  }
}
