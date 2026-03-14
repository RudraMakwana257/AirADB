import 'package:flutter/material.dart';

import '../../main.dart';
import '../../presentation/theme/app_theme.dart';

/// Global service for displaying Toast/Snackbar messages
class ToastService {
  ToastService._();

  /// Shows an error toast message
  static void showError(String message) {
    _showSnackBar(message, isError: true);
  }

  /// Shows a success toast message
  static void showSuccess(String message) {
    _showSnackBar(message, isError: false);
  }

  /// Internal method to construct and display the SnackBar
  static void _showSnackBar(String message, {required bool isError}) {
    final context = AirADBDevApp.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    // Check if there's actually a Scaffold in the widget tree before showing SnackBar
    // This prevents the "_scaffolds.isNotEmpty" assertion error when called
    // before the UI has been fully initialized
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold == null) {
      // No Scaffold available yet - silently skip showing the toast
      // The error will still be logged in the connection provider's log
      return;
    }

    final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
    if (scaffoldMessenger == null) return;

    scaffoldMessenger.hideCurrentSnackBar();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.body.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white,
          onPressed: () {
            scaffoldMessenger.hideCurrentSnackBar();
          },
        ),
      ),
    );
  }
}
