// Settings Screen for AirADB
//
// This screen provides comprehensive settings management including ADB path
// configuration, auto-reconnect, logging levels, and application information.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/adb_path_service.dart';
import '../../core/services/logger_service.dart';
import '../../core/services/toast_service.dart';
import '../providers/connection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_dialog.dart';

/// Settings screen widget
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Settings state
  bool _autoReconnect = false;
  bool _autoDisconnectOnClose = false;
  LogLevel _logLevel = LogLevel.info;

  // ADB path state
  String _currentAdbPath = '';
  String _adbStatus = 'Checking...';
  bool _isAdbValid = false;
  bool _isAdbManual = false;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadAdbStatus();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _autoReconnect = prefs.getBool('auto_reconnect') ?? false;
        _autoDisconnectOnClose =
            prefs.getBool('auto_disconnect_on_close') ?? false;

        final logLevelStr = prefs.getString('log_level');
        if (logLevelStr != null) {
          _logLevel = LogLevel.values.firstWhere(
            (l) => l.name == logLevelStr,
            orElse: () => LogLevel.info,
          );
        }
      });
    } catch (e) {
      // Use defaults
    }
  }

  Future<void> _loadAdbStatus() async {
    await adbPathService.initialize();
    setState(() {
      _currentAdbPath = adbPathService.configuredPath ?? 'Not configured';
      _adbStatus = adbPathService.getAdbStatus();
      _isAdbValid = adbPathService.isAdbValid;
      _isAdbManual = adbPathService.pathSource == AdbPathSource.manual;
    });
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auto_reconnect', _autoReconnect);
      await prefs.setBool('auto_disconnect_on_close', _autoDisconnectOnClose);
      await prefs.setString('log_level', _logLevel.name);

      // Update logger level
      await logger.setLevel(_logLevel);
    } catch (e) {
      ToastService.showError('Failed to save settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text('Settings', style: AppTextStyles.headline),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Configure application preferences',
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.xl),

          // ADB Configuration Section
          _buildSection(
            title: 'ADB Configuration',
            icon: Icons.developer_mode,
            children: [_buildAdbPathSection()],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Connection Settings Section
          _buildSection(
            title: 'Connection',
            icon: Icons.wifi,
            children: [
              _buildSwitchSetting(
                title: 'Auto-reconnect',
                subtitle:
                    'Automatically reconnect to previously connected devices on app launch',
                value: _autoReconnect,
                onChanged: (value) {
                  setState(() => _autoReconnect = value);
                  _saveSettings();
                },
              ),
              const Divider(color: AppColors.border),
              _buildSwitchSetting(
                title: 'Disconnect on close',
                subtitle:
                    'Automatically disconnect wireless connection when the app closes',
                value: _autoDisconnectOnClose,
                onChanged: (value) {
                  setState(() => _autoDisconnectOnClose = value);
                  _saveSettings();
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Logging Section
          _buildSection(
            title: 'Logging',
            icon: Icons.description,
            children: [
              _buildLogLevelSetting(),
              const Divider(color: AppColors.border),
              _buildExportLogsButton(),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // About Section
          _buildSection(
            title: 'About',
            icon: Icons.info_outline,
            children: [
              _buildAboutInfo(),
              const Divider(color: AppColors.border),
              _buildResetButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(title, style: AppTextStyles.subtitle),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Material(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(AppSpacing.radiusLg),
              bottomRight: Radius.circular(AppSpacing.radiusLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdbPathSection() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ADB Path', style: AppTextStyles.body),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _currentAdbPath,
                      style: AppTextStyles.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_isValidating)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: _isAdbValid
                      ? AppColors.success.withValues(alpha: 0.2)
                      : AppColors.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isAdbValid ? Icons.check_circle : Icons.error,
                      size: 14,
                      color: _isAdbValid ? AppColors.success : AppColors.error,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _adbStatus,
                      style: AppTextStyles.caption.copyWith(
                        color:
                            _isAdbValid ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isAdbManual) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    'Manual',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Browse',
                  icon: Icons.folder_open,
                  variant: AppButtonVariant.secondary,
                  onPressed: _browseAdbPath,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Auto-detect',
                  icon: Icons.search,
                  variant: AppButtonVariant.secondary,
                  onPressed: _autoDetectAdb,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchSetting({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.xs),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildLogLevelSetting() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Log Level', style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Control verbosity of logged information',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButton<LogLevel>(
            value: _logLevel,
            isExpanded: true,
            dropdownColor: AppColors.surface,
            items: LogLevel.values.map((level) {
              return DropdownMenuItem(
                value: level,
                child: Text(level.name.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _logLevel = value);
                _saveSettings();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExportLogsButton() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Export Logs', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Save logs to a file for troubleshooting',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          AppButton(
            label: 'Export',
            icon: Icons.download,
            variant: AppButtonVariant.secondary,
            onPressed: _exportLogs,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Image.asset(
                  'assets/images/logo.jpg',
                  width: 45,
                  height: 45,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppConstants.appTitle, style: AppTextStyles.subtitle),
                    Text(
                      'Version ${AppConstants.appVersion}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Wireless ADB Debugging Automation Tool for Android',
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reset Settings', style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Clear all preferences and restore defaults',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          AppButton(
            label: 'Reset',
            icon: Icons.refresh,
            variant: AppButtonVariant.danger,
            onPressed: _resetSettings,
          ),
        ],
      ),
    );
  }

  void _browseAdbPath() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['exe'],
      dialogTitle: 'Select ADB Executable',
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      setState(() => _isValidating = true);
      final validationResult = await adbPathService.setManualPath(path);
      setState(() {
        _isValidating = false;
        _currentAdbPath = validationResult.path;
        _adbStatus = validationResult.isValid
            ? 'v${validationResult.version} (Manual)'
            : 'Invalid: ${validationResult.error}';
        _isAdbValid = validationResult.isValid;
        _isAdbManual = validationResult.isValid;
      });

      if (validationResult.isValid) {
        // Refresh device detection
        if (mounted) {
          context.read<ConnectionProvider>().checkAdb();
        }
      }
    }
  }

  void _autoDetectAdb() async {
    setState(() => _isValidating = true);

    // Clear prefs and force re-detect
    await adbPathService.clearAndRedetect();

    // The service now holds the new state
    final isValid = adbPathService.isAdbValid;

    setState(() {
      _isValidating = false;
      _currentAdbPath = adbPathService.configuredPath ?? 'Not found';
      _adbStatus = isValid
          ? 'v${adbPathService.lastValidation?.version} (Auto)'
          : 'Not found';
      _isAdbValid = isValid;
      _isAdbManual = false;
    });

    if (isValid && mounted) {
      context.read<ConnectionProvider>().checkAdb();
    }
  }

  void _exportLogs() async {
    try {
      // Get documents directory for export
      final logs = await logger.exportLogs(
        Platform.environment['USERPROFILE'] ?? '.',
      );
      if (logs != null && mounted) {
        ToastService.showSuccess('Logs exported to: $logs');
      } else if (mounted) {
        ToastService.showError('Failed to export logs');
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError('Export error: $e');
      }
    }
  }

  void _resetSettings() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Reset Settings',
      message:
          'This will clear all your preferences and restore default settings. Continue?',
      confirmText: 'Reset',
      isDanger: true,
    );

    if (confirmed == true) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auto_reconnect');
        await prefs.remove('auto_disconnect_on_close');
        await prefs.remove('log_level');

        await adbPathService.clearAndRedetect();

        setState(() {
          _autoReconnect = false;
          _autoDisconnectOnClose = false;
          _logLevel = LogLevel.info;

          _currentAdbPath = adbPathService.configuredPath ?? 'Not configured';
          _adbStatus = adbPathService.getAdbStatus();
          _isAdbValid = adbPathService.isAdbValid;
          _isAdbManual = false;
        });

        await logger.setLevel(LogLevel.info);

        if (mounted) {
          context.read<ConnectionProvider>().checkAdb();
          ToastService.showSuccess('Settings reset to defaults');
        }
      } catch (e) {
        if (mounted) {
          ToastService.showError('Reset Failed: $e');
        }
      }
    }
  }
}
