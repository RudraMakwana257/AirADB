// Toast Notification System for AirADB
//
// This file provides a toast notification system positioned in the top-right
// corner for transient user feedback.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Toast types
enum ToastType {
  /// Success toast
  success,

  /// Error toast
  error,

  /// Warning toast
  warning,

  /// Info toast
  info,
}

/// Toast notification data
class ToastData {
  final String id;
  final String message;
  final ToastType type;
  final Duration duration;
  final VoidCallback? onTap;

  ToastData({
    required this.id,
    required this.message,
    required this.type,
    this.duration = const Duration(seconds: 3),
    this.onTap,
  });
}

/// Toast notification widget
class ToastNotification extends StatefulWidget {
  final ToastData toast;
  final VoidCallback onDismiss;

  const ToastNotification({
    super.key,
    required this.toast,
    required this.onDismiss,
  });

  @override
  State<ToastNotification> createState() => _ToastNotificationState();
}

class _ToastNotificationState extends State<ToastNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: AppDurations.toastFade,
    );
    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.emphasis),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.standard),
    );

    _animationController.forward();

    // Auto dismiss after duration
    Future.delayed(widget.toast.duration, () {
      if (mounted) {
        _dismiss();
      }
    });
  }

  void _dismiss() async {
    await _animationController.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() {
    switch (widget.toast.type) {
      case ToastType.success:
        return AppColors.success;
      case ToastType.error:
        return AppColors.error;
      case ToastType.warning:
        return AppColors.warning;
      case ToastType.info:
        return AppColors.info;
    }
  }

  IconData _getIcon() {
    switch (widget.toast.type) {
      case ToastType.success:
        return Icons.check_circle_outline;
      case ToastType.error:
        return Icons.error_outline;
      case ToastType.warning:
        return Icons.warning_amber_outlined;
      case ToastType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _getBackgroundColor();

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_slideAnimation.value * 100, 0),
          child: Opacity(opacity: _fadeAnimation.value, child: child),
        );
      },
      child: GestureDetector(
        onTap: widget.toast.onTap ?? _dismiss,
        onHorizontalDragEnd: (_) => _dismiss(),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.elevatedSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: backgroundColor.withValues(alpha: 0.5),
              width: 1,
            ),
            boxShadow: AppShadows.elevated,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: backgroundColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(_getIcon(), color: backgroundColor, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Text(
                  widget.toast.message,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: _dismiss,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Icon(
                    Icons.close,
                    color: AppColors.textTertiary,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Toast overlay manager
class ToastManager extends ChangeNotifier {
  final List<ToastData> _toasts = [];

  List<ToastData> get toasts => List.unmodifiable(_toasts);

  void show(ToastData toast) {
    _toasts.add(toast);
    notifyListeners();
  }

  void showMessage(String message, ToastType type) {
    show(
      ToastData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: message,
        type: type,
      ),
    );
  }

  void showSuccess(String message) => showMessage(message, ToastType.success);
  void showError(String message) => showMessage(message, ToastType.error);
  void showWarning(String message) => showMessage(message, ToastType.warning);
  void showInfo(String message) => showMessage(message, ToastType.info);

  void dismiss(String id) {
    _toasts.removeWhere((toast) => toast.id == id);
    notifyListeners();
  }

  void dismissAll() {
    _toasts.clear();
    notifyListeners();
  }
}

/// Toast overlay entry point
class ToastOverlay {
  static OverlayEntry? _overlayEntry;
  static final ToastManager _manager = ToastManager();

  static ToastManager get manager => _manager;

  static void _ensureOverlay(BuildContext context) {
    if (_overlayEntry == null) {
      final overlay = Overlay.of(context);
      _overlayEntry = OverlayEntry(
        builder: (context) => _ToastOverlayWidget(manager: _manager),
      );
      overlay.insert(_overlayEntry!);
    }
  }

  static void init(BuildContext context) {
    _ensureOverlay(context);
  }

  static void show(BuildContext context, ToastData toast) {
    _ensureOverlay(context);
    _manager.show(toast);
  }

  static void showSuccess(BuildContext context, String message) {
    show(
      context,
      ToastData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: message,
        type: ToastType.success,
      ),
    );
  }

  static void showError(BuildContext context, String message) {
    show(
      context,
      ToastData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: message,
        type: ToastType.error,
      ),
    );
  }

  static void showWarning(BuildContext context, String message) {
    show(
      context,
      ToastData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: message,
        type: ToastType.warning,
      ),
    );
  }

  static void showInfo(BuildContext context, String message) {
    show(
      context,
      ToastData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: message,
        type: ToastType.info,
      ),
    );
  }

  static void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _ToastOverlayWidget extends StatelessWidget {
  final ToastManager manager;

  const _ToastOverlayWidget({required this.manager});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: AppSpacing.titleBarHeight + AppSpacing.md,
      right: AppSpacing.md,
      width: 320,
      child: ListenableBuilder(
        listenable: manager,
        builder: (context, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: manager.toasts.map((toast) {
              return ToastNotification(
                key: ValueKey(toast.id),
                toast: toast,
                onDismiss: () => manager.dismiss(toast.id),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

/// Helper extension for showing toasts from BuildContext
extension ToastContextExtension on BuildContext {
  void showToast(ToastData toast) => ToastOverlay.show(this, toast);
  void showSuccessToast(String message) =>
      ToastOverlay.showSuccess(this, message);
  void showErrorToast(String message) => ToastOverlay.showError(this, message);
  void showWarningToast(String message) =>
      ToastOverlay.showWarning(this, message);
  void showInfoToast(String message) => ToastOverlay.showInfo(this, message);
}
