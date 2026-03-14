// Update Dialog for AirADB
//
// This dialog shows when a new version is available.

import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/services/version_service.dart';
import '../../theme/app_theme.dart';
import 'app_dialog.dart';
import 'app_button.dart';

/// Dialog for showing available updates
class UpdateDialog extends StatelessWidget {
  /// Update information
  final UpdateInfo updateInfo;

  const UpdateDialog({super.key, required this.updateInfo});

  /// Show the update dialog
  static Future<void> show({
    required BuildContext context,
    required UpdateInfo updateInfo,
  }) {
    return AppDialog.show(
      context: context,
      title: 'Update Available',
      content: UpdateDialog(updateInfo: updateInfo),
      actions: [
        AppButton(
          label: 'Later',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Download Update',
          variant: AppButtonVariant.primary,
          onPressed: () {
            Navigator.of(context).pop();
            // Open download URL in default browser
            _openDownloadLink(updateInfo.remoteInfo?.downloadUrl);
          },
        ),
      ],
      barrierDismissible: false,
    );
  }

  /// Open the download link in default browser
  static void _openDownloadLink(String? url) {
    if (url != null && url.isNotEmpty) {
      // Use flutter's url_launcher or process to open URL
      // For now, we'll use a simple shell command
      // In production, add url_launcher package
      try {
        Process.run('cmd', ['/c', 'start', url]);
      } catch (e) {
        debugPrint('Failed to open URL: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final remoteInfo = updateInfo.remoteInfo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Version info
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.accent.withAlpha(25),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(
                Icons.system_update_alt,
                color: AppColors.accent,
                size: 32,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AirADB ${remoteInfo?.version ?? 'Unknown'}',
                    style: AppTextStyles.title,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Current version: ${updateInfo.currentVersion}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        // Release notes
        if (remoteInfo != null) ...[
          Text("What's New", style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.sm),
          Container(
            constraints: const BoxConstraints(maxHeight: 150),
            decoration: BoxDecoration(
              color: AppColors.primaryBackground,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.all(AppSpacing.sm),
              itemCount: remoteInfo.getReleaseNotes().length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        remoteInfo.getReleaseNotes()[index],
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.md),

        // Release date
        if (remoteInfo?.releaseDate.isNotEmpty ?? false)
          Text(
            'Released: ${remoteInfo?.releaseDate}',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
      ],
    );
  }
}

/// Error dialog for version check failures
class UpdateErrorDialog extends StatelessWidget {
  /// Error message
  final String message;

  const UpdateErrorDialog({super.key, required this.message});

  /// Show the error dialog
  static Future<void> show({
    required BuildContext context,
    required String message,
  }) {
    return AppDialog.show(
      context: context,
      title: 'Update Check Failed',
      content: UpdateErrorDialog(message: message),
      actions: [
        AppButton(
          label: 'OK',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 32,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Unable to check for updates',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
