import 'package:flutter/material.dart';

import '../../../domain/entities/device_info.dart';
import '../../theme/app_theme.dart';
import '../../../core/errors/exceptions.dart';

class ConnectionStatusIndicator extends StatefulWidget {
  final AdbConnectionState state;

  final String message;

  final bool isAdbReady;

  final bool isDeviceConnected;

  final DeviceInfo? device;

  const ConnectionStatusIndicator({
    super.key,
    required this.state,
    required this.message,
    this.isAdbReady = false,
    this.isDeviceConnected = false,
    this.device,
  });

  @override
  State<ConnectionStatusIndicator> createState() =>
      _ConnectionStatusIndicatorState();
}

class _ConnectionStatusIndicatorState extends State<ConnectionStatusIndicator>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  late AnimationController _dotController;
  late Animation<double> _dotAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _dotAnimation = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _dotController, curve: Curves.easeInOut));

    if (_isConnectingState(widget.state)) {
      _pulseController.repeat(reverse: true);
    }
    if (widget.state == AdbConnectionState.connected) {
      _dotController.repeat(reverse: true);
    }
  }

  bool _isConnectingState(AdbConnectionState state) {
    return state == AdbConnectionState.connecting ||
        state == AdbConnectionState.checkingAdb ||
        state == AdbConnectionState.activatingTcpIp ||
        state == AdbConnectionState.detectingIp ||
        state == AdbConnectionState.detectingDevice ||
        state == AdbConnectionState.verifying;
  }

  Color _getStatusColor() {
    switch (widget.state) {
      case AdbConnectionState.connected:
        return AppColors.connected;
      case AdbConnectionState.error:
        return AppColors.connectionError;
      case AdbConnectionState.connecting:
      case AdbConnectionState.checkingAdb:
      case AdbConnectionState.activatingTcpIp:
      case AdbConnectionState.detectingIp:
      case AdbConnectionState.detectingDevice:
      case AdbConnectionState.verifying:
        return AppColors.connecting;
      case AdbConnectionState.idle:
        if (!widget.isAdbReady) return AppColors.warning;
        if (!widget.isDeviceConnected) return AppColors.disconnected;
        return AppColors.disconnected;
    }
  }

  IconData _getStatusIcon() {
    switch (widget.state) {
      case AdbConnectionState.connected:
        return Icons.wifi;
      case AdbConnectionState.error:
        return Icons.error_outline;
      case AdbConnectionState.connecting:
      case AdbConnectionState.checkingAdb:
      case AdbConnectionState.activatingTcpIp:
      case AdbConnectionState.detectingIp:
      case AdbConnectionState.detectingDevice:
      case AdbConnectionState.verifying:
        return Icons.sync;
      case AdbConnectionState.idle:
        if (!widget.isAdbReady) return Icons.warning_amber;
        if (!widget.isDeviceConnected) return Icons.usb;
        return Icons.smartphone;
    }
  }

  String _getStatusTitle() {
    switch (widget.state) {
      case AdbConnectionState.connected:
        return widget.device?.displayName ?? 'Wireless Debugging Active';
      case AdbConnectionState.error:
        return 'Connection Failed';
      case AdbConnectionState.connecting:
      case AdbConnectionState.checkingAdb:
      case AdbConnectionState.activatingTcpIp:
      case AdbConnectionState.detectingIp:
      case AdbConnectionState.detectingDevice:
      case AdbConnectionState.verifying:
        return 'Connecting...';
      case AdbConnectionState.idle:
        if (!widget.isAdbReady) return 'ADB Not Ready';
        if (!widget.isDeviceConnected) return 'No Device Connected';
        return widget.device?.displayName ?? 'Ready to Connect';
    }
  }

  String _getStatusBadgeLabel() {
    switch (widget.state) {
      case AdbConnectionState.connected:
        return 'Connected';
      case AdbConnectionState.error:
        return 'Error';
      case AdbConnectionState.connecting:
      case AdbConnectionState.checkingAdb:
      case AdbConnectionState.activatingTcpIp:
      case AdbConnectionState.detectingIp:
      case AdbConnectionState.detectingDevice:
      case AdbConnectionState.verifying:
        return 'Connecting';
      case AdbConnectionState.idle:
        return 'Disconnected';
    }
  }

  @override
  void didUpdateWidget(ConnectionStatusIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      if (_isConnectingState(widget.state)) {
        if (!_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        }
        _dotController.stop();
        _dotController.reset();
      } else if (widget.state == AdbConnectionState.connected) {
        _pulseController.stop();
        _pulseController.reset();
        if (!_dotController.isAnimating) {
          _dotController.repeat(reverse: true);
        }
      } else {
        _pulseController.stop();
        _pulseController.reset();
        _dotController.stop();
        _dotController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: statusColor, width: 2),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isConnectingState(widget.state)
                    ? _pulseAnimation.value
                    : 1.0,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    boxShadow: _isConnectingState(widget.state)
                        ? [
                            BoxShadow(
                              color: statusColor.withValues(alpha: 0.3),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(_getStatusIcon(), size: 32, color: statusColor),
                ),
              );
            },
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusTitle(),
                  style: AppTextStyles.title.copyWith(color: statusColor),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.state == AdbConnectionState.connected
                      ? '${widget.message}\n(You can safely unplug the USB cable now)'
                      : widget.message,
                  style: AppTextStyles.body.copyWith(
                    color: statusColor.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.state == AdbConnectionState.connected)
                  AnimatedBuilder(
                    animation: _dotAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: _dotAnimation.value,
                          ),
                          shape: BoxShape.circle,
                        ),
                      );
                    },
                  ),
                Text(
                  _getStatusBadgeLabel(),
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact status indicator for smaller spaces
class CompactStatusIndicator extends StatelessWidget {
  final AdbConnectionState state;
  final bool isAdbReady;
  final bool isDeviceConnected;

  const CompactStatusIndicator({
    super.key,
    required this.state,
    this.isAdbReady = false,
    this.isDeviceConnected = false,
  });

  Color _getDotColor() {
    switch (state) {
      case AdbConnectionState.connected:
        return AppColors.connected;
      case AdbConnectionState.error:
        return AppColors.connectionError;
      case AdbConnectionState.connecting:
      case AdbConnectionState.checkingAdb:
      case AdbConnectionState.activatingTcpIp:
      case AdbConnectionState.detectingIp:
      case AdbConnectionState.detectingDevice:
      case AdbConnectionState.verifying:
        return AppColors.connecting;
      case AdbConnectionState.idle:
        if (!isAdbReady) return AppColors.warning;
        if (!isDeviceConnected) return AppColors.disconnected;
        return AppColors.disconnected;
    }
  }

  String _getLabel() {
    switch (state) {
      case AdbConnectionState.connected:
        return 'Connected';
      case AdbConnectionState.error:
        return 'Error';
      case AdbConnectionState.connecting:
      case AdbConnectionState.checkingAdb:
      case AdbConnectionState.activatingTcpIp:
      case AdbConnectionState.detectingIp:
      case AdbConnectionState.detectingDevice:
      case AdbConnectionState.verifying:
        return 'Connecting';
      case AdbConnectionState.idle:
        if (!isAdbReady) return 'ADB Not Ready';
        if (!isDeviceConnected) return 'No Device';
        return 'Ready';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = _getDotColor();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: dotColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
        border: Border.all(color: dotColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            _getLabel(),
            style: AppTextStyles.caption.copyWith(
              color: dotColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
