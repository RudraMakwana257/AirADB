import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Button variants
enum AppButtonVariant {
  /// Primary button - filled with accent color
  primary,

  /// Secondary button - outlined style
  secondary,

  /// Ghost button - transparent with hover effect
  ghost,

  /// Danger button - filled with error color
  danger,
}

/// Button sizes
enum AppButtonSize {
  /// Small button
  small,

  /// Medium button (default)
  medium,

  /// Large button
  large,
}

class AppButton extends StatefulWidget {
  final String label;

  final IconData? icon;

  final AppButtonVariant variant;

  final AppButtonSize size;

  final bool isEnabled;

  final bool isLoading;

  final VoidCallback? onPressed;

  final bool isFullWidth;

  final String? tooltip;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isEnabled = true,
    this.isLoading = false,
    this.onPressed,
    this.isFullWidth = false,
    this.tooltip,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: AppDurations.fast,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.standard),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.standard),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  bool get _isInteractive => widget.isEnabled && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final button = _buildButton();

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: button);
    }

    return button;
  }

  Widget _buildButton() {
    return MouseRegion(
      onEnter: (_) {
        if (_isInteractive) {
          setState(() => _isHovered = true);
        }
      },
      onExit: (_) {
        if (_isInteractive) {
          setState(() {
            _isHovered = false;
            _isPressed = false;
          });
        }
      },
      cursor: _isInteractive
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTapDown: _isInteractive
            ? (_) {
                setState(() => _isPressed = true);
                _animationController.forward();
              }
            : null,
        onTapUp: _isInteractive
            ? (_) {
                setState(() => _isPressed = false);
                _animationController.reverse();
              }
            : null,
        onTapCancel: _isInteractive
            ? () {
                setState(() => _isPressed = false);
                _animationController.reverse();
              }
            : null,
        onTap: _isInteractive ? widget.onPressed : null,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedContainer(
                duration: AppDurations.fast,
                curve: AppCurves.standard,
                width: widget.isFullWidth ? double.infinity : null,
                padding: _getPadding(),
                decoration: _getDecoration(),
                child: _buildContent(),
              ),
            );
          },
        ),
      ),
    );
  }

  EdgeInsetsGeometry _getPadding() {
    switch (widget.size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        );
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        );
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        );
    }
  }

  BoxDecoration _getDecoration() {
    Color backgroundColor;
    Color borderColor;
    double borderWidth = 1;

    if (!widget.isEnabled || widget.isLoading) {
      backgroundColor = AppColors.disabled;
      borderColor = AppColors.disabled;
    } else {
      switch (widget.variant) {
        case AppButtonVariant.primary:
          backgroundColor = _isPressed
              ? AppColors.accent.withValues(alpha: 0.8)
              : (_isHovered
                  ? AppColors.accent.withValues(alpha: 0.9)
                  : AppColors.accent);
          borderColor = AppColors.accent;
          break;
        case AppButtonVariant.secondary:
          backgroundColor = _isPressed
              ? AppColors.hoverBackground
              : (_isHovered
                  ? AppColors.hoverBackground.withValues(alpha: 0.5)
                  : AppColors.surface);
          borderColor = AppColors.border;
          break;
        case AppButtonVariant.ghost:
          backgroundColor = _isPressed
              ? AppColors.activeBackground
              : (_isHovered ? AppColors.hoverBackground : AppColors.surface);
          borderColor = AppColors.surface;
          borderWidth = 0;
          break;
        case AppButtonVariant.danger:
          backgroundColor = _isPressed
              ? AppColors.error.withValues(alpha: 0.8)
              : (_isHovered
                  ? AppColors.error.withValues(alpha: 0.9)
                  : AppColors.error);
          borderColor = AppColors.error;
          break;
      }
    }

    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: widget.variant == AppButtonVariant.primary && widget.isEnabled
          ? [
              BoxShadow(
                color: AppColors.accent.withValues(
                  alpha: _glowAnimation.value * 0.3,
                ),
                blurRadius: 8 * _glowAnimation.value,
                offset: Offset(0, 2 * _glowAnimation.value),
              ),
            ]
          : null,
    );
  }

  Widget _buildContent() {
    final textStyle = _getTextStyle();
    final iconSize = _getIconSize();

    if (widget.isLoading) {
      return Row(
        mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(_getLoadingColor()),
            ),
          ),
          if (widget.label.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(widget.label, style: textStyle),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: iconSize, color: _getIconColor()),
          if (widget.label.isNotEmpty) const SizedBox(width: AppSpacing.sm),
        ],
        if (widget.label.isNotEmpty) Text(widget.label, style: textStyle),
      ],
    );
  }

  TextStyle _getTextStyle() {
    final baseStyle = widget.size == AppButtonSize.small
        ? AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)
        : (widget.size == AppButtonSize.large
            ? AppTextStyles.subtitle
            : AppTextStyles.button);

    Color textColor;

    if (!widget.isEnabled || widget.isLoading) {
      textColor = AppColors.textTertiary;
    } else {
      switch (widget.variant) {
        case AppButtonVariant.primary:
        case AppButtonVariant.danger:
          textColor = AppColors.textOnAccent;
          break;
        case AppButtonVariant.secondary:
        case AppButtonVariant.ghost:
          textColor =
              _isHovered ? AppColors.textPrimary : AppColors.textSecondary;
          break;
      }
    }

    return baseStyle.copyWith(color: textColor);
  }

  double _getIconSize() {
    switch (widget.size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 24;
    }
  }

  Color _getIconColor() {
    if (!widget.isEnabled || widget.isLoading) {
      return AppColors.textTertiary;
    }

    switch (widget.variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return AppColors.textOnAccent;
      case AppButtonVariant.secondary:
      case AppButtonVariant.ghost:
        return _isHovered ? AppColors.textPrimary : AppColors.textSecondary;
    }
  }

  Color _getLoadingColor() {
    if (!widget.isEnabled) {
      return AppColors.textTertiary;
    }

    switch (widget.variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return AppColors.textOnAccent;
      case AppButtonVariant.secondary:
      case AppButtonVariant.ghost:
        return AppColors.textSecondary;
    }
  }
}

/// Icon button variant
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? color;
  final Color? backgroundColor;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 40,
    this.color,
    this.backgroundColor,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    final button = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor:
          isEnabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: _isHovered
                ? (widget.backgroundColor ?? AppColors.hoverBackground)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Center(
            child: Icon(
              widget.icon,
              size: widget.size * 0.5,
              color: widget.color ??
                  (isEnabled
                      ? (_isHovered
                          ? AppColors.textPrimary
                          : AppColors.textSecondary)
                      : AppColors.textTertiary),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: button);
    }

    return button;
  }
}
