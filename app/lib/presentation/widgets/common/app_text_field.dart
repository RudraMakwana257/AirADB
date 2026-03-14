// Styled Input Field Components for AirADB
//
// This file provides styled input field components featuring focus glow
// effects and inner shadows for depth.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

/// Styled text input field
class AppTextField extends StatefulWidget {
  /// Controller for the text field
  final TextEditingController? controller;

  /// Hint text
  final String? hintText;

  /// Label text
  final String? labelText;

  /// Prefix icon
  final IconData? prefixIcon;

  /// Suffix widget
  final Widget? suffixIcon;

  /// Whether the field is enabled
  final bool isEnabled;

  /// Whether to obscure text (for passwords)
  final bool obscureText;

  /// Callback when text changes
  final ValueChanged<String>? onChanged;

  /// Callback when editing is complete
  final VoidCallback? onEditingComplete;

  /// Callback when submitted
  final ValueChanged<String>? onSubmitted;

  /// Focus node
  final FocusNode? focusNode;

  /// Input formatters
  final List<TextInputFormatter>? inputFormatters;

  /// Keyboard type
  final TextInputType keyboardType;

  /// Max lines
  final int maxLines;

  /// Error text
  final String? errorText;

  /// Whether to autofocus
  final bool autofocus;

  const AppTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.isEnabled = true,
    this.obscureText = false,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.focusNode,
    this.inputFormatters,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.errorText,
    this.autofocus = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField>
    with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _animationController;
  late Animation<double> _focusAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);

    _animationController = AnimationController(
      vsync: this,
      duration: AppDurations.normal,
    );
    _focusAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.standard),
    );
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    _animationController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelText != null) ...[
          Text(widget.labelText!, style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.xs),
        ],
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Material(
                color: Colors.transparent,
                child: Container(
                  decoration: _getDecoration(),
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    enabled: widget.isEnabled,
                    obscureText: widget.obscureText,
                    onChanged: widget.onChanged,
                    onEditingComplete: widget.onEditingComplete,
                    onSubmitted: widget.onSubmitted,
                    inputFormatters: widget.inputFormatters,
                    keyboardType: widget.keyboardType,
                    maxLines: widget.maxLines,
                    autofocus: widget.autofocus,
                    style: AppTextStyles.body,
                    cursorColor: AppColors.accent,
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: AppTextStyles.bodySecondary,
                      prefixIcon: widget.prefixIcon != null
                          ? Icon(
                              widget.prefixIcon,
                              color: _focusNode.hasFocus
                                  ? AppColors.accent
                                  : AppColors.textTertiary,
                              size: 20,
                            )
                          : null,
                      suffixIcon: widget.suffixIcon,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      isDense: true,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.errorText!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }

  BoxDecoration _getDecoration() {
    Color backgroundColor = AppColors.elevatedSurface;
    Color borderColor = AppColors.border;
    double borderWidth = 1;

    if (!widget.isEnabled) {
      backgroundColor = AppColors.disabled.withValues(alpha: 0.3);
      borderColor = AppColors.subtleBorder;
    } else if (_hasError) {
      borderColor = AppColors.error;
      borderWidth = 2;
    } else if (_focusNode.hasFocus) {
      borderColor = AppColors.accent;
      borderWidth = 2;
    } else if (_isHovered) {
      borderColor = AppColors.border;
    }

    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: _focusNode.hasFocus && !_hasError
          ? [
              BoxShadow(
                color: AppColors.accent.withValues(
                  alpha: _focusAnimation.value * 0.2,
                ),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ]
          : null,
    );
  }
}

/// Styled dropdown/select field
class AppDropdownField<T> extends StatefulWidget {
  /// List of dropdown items
  final List<DropdownMenuItem<T>> items;

  /// Currently selected value
  final T? value;

  /// Hint text
  final String? hintText;

  /// Label text
  final String? labelText;

  /// Prefix icon
  final IconData? prefixIcon;

  /// Callback when value changes
  final ValueChanged<T?>? onChanged;

  /// Whether the field is enabled
  final bool isEnabled;

  const AppDropdownField({
    super.key,
    required this.items,
    this.value,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.onChanged,
    this.isEnabled = true,
  });

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelText != null) ...[
          Text(widget.labelText!, style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.xs),
        ],
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Container(
            decoration: BoxDecoration(
              color: widget.isEnabled
                  ? AppColors.elevatedSurface
                  : AppColors.disabled.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: _isHovered ? AppColors.border : AppColors.border,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: widget.value,
                items: widget.items,
                onChanged: widget.isEnabled ? widget.onChanged : null,
                hint: widget.hintText != null
                    ? Text(widget.hintText!, style: AppTextStyles.bodySecondary)
                    : null,
                isExpanded: true,
                dropdownColor: AppColors.elevatedSurface,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: _isHovered
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Search input field with icon
class AppSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  const AppSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      hintText: hintText,
      prefixIcon: Icons.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      suffixIcon: controller != null && controller!.text.isNotEmpty
          ? GestureDetector(
              onTap: () {
                controller!.clear();
                onClear?.call();
              },
              child: const Icon(
                Icons.close,
                color: AppColors.textTertiary,
                size: 20,
              ),
            )
          : null,
    );
  }
}
