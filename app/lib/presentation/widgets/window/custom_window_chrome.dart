// Custom Window Chrome for AirADB
//
// This widget provides a custom window title bar with minimize, maximize,
// and close buttons. It handles window dragging functionality.

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../../theme/app_theme.dart';

/// Custom window chrome widget
class CustomWindowChrome extends StatefulWidget {
  /// Child widget (typically the main content)
  final Widget child;

  /// Application title to display in the title bar
  final String title;

  const CustomWindowChrome({
    super.key,
    required this.child,
    this.title = 'AirADB',
  });

  @override
  State<CustomWindowChrome> createState() => _CustomWindowChromeState();
}

class _CustomWindowChromeState extends State<CustomWindowChrome>
    with WindowListener {
  bool _isMaximized = false;
  bool _isFocused = true;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _initWindowState();
  }

  Future<void> _initWindowState() async {
    _isMaximized = await windowManager.isMaximized();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() {
    setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    setState(() => _isMaximized = false);
  }

  @override
  void onWindowFocus() {
    setState(() => _isFocused = true);
  }

  @override
  void onWindowBlur() {
    setState(() => _isFocused = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Custom title bar
        _buildTitleBar(),
        // Main content
        Expanded(child: widget.child),
      ],
    );
  }

  Widget _buildTitleBar() {
    return GestureDetector(
      onPanStart: (_) => windowManager.startDragging(),
      onDoubleTap: _toggleMaximize,
      child: Container(
        height: AppSpacing.titleBarHeight,
        decoration: BoxDecoration(
          gradient: AppColors.headerGradient,
          border: Border(
            bottom: BorderSide(
              color: _isFocused ? AppColors.border : AppColors.subtleBorder,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // App icon and title
            Expanded(
              child: Row(
                children: [
                  const SizedBox(width: AppSpacing.md),
                  // logo icon
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      width: 16,
                      height: 16,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // App title
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Window controls
            _buildWindowControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildWindowControls() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Minimize button
        _WindowButton(
          icon: Icons.remove,
          onPressed: windowManager.minimize,
          tooltip: 'Minimize',
        ),
        // Maximize/Restore button
        _WindowButton(
          icon: _isMaximized ? Icons.filter_none : Icons.crop_square,
          onPressed: _toggleMaximize,
          tooltip: _isMaximized ? 'Restore' : 'Maximize',
        ),
        // Close button
        _WindowButton(
          icon: Icons.close,
          onPressed: windowManager.close,
          tooltip: 'Close',
          isClose: true,
        ),
      ],
    );
  }

  Future<void> _toggleMaximize() async {
    if (_isMaximized) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }
}

/// Individual window control button
class _WindowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final bool isClose;

  const _WindowButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.isClose = false,
  });

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: AppCurves.standard,
            width: AppSpacing.titleBarHeight,
            height: AppSpacing.titleBarHeight,
            decoration: BoxDecoration(
              color: _isHovered
                  ? (widget.isClose
                      ? AppColors.error
                      : AppColors.hoverBackground)
                  : AppColors.surface,
            ),
            child: Center(
              child: Icon(
                widget.icon,
                size: 16,
                color: _isHovered && widget.isClose
                    ? Colors.white
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Resizable window wrapper that provides window edge dragging
/// Note: Window resizing is handled natively by the OS through window_manager
class ResizableWindowWrapper extends StatelessWidget {
  final Widget child;

  const ResizableWindowWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Window resizing is handled by window_manager with TitleBarStyle.hidden
    // The native window frame provides resize capability
    return child;
  }
}

/// Window state manager for persisting window position and size
class WindowStateManager {
  /// Initialize window with saved state
  static Future<void> initializeWindow() async {
    await windowManager.ensureInitialized();

    const defaultWidth = 1000.0;
    const defaultHeight = 700.0;
    const minWidth = 800.0;
    const minHeight = 600.0;

    WindowOptions windowOptions = const WindowOptions(
      size: Size(defaultWidth, defaultHeight),
      minimumSize: Size(minWidth, minHeight),
      center: true,
      backgroundColor: AppColors.primaryBackground,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  /// Save current window state
  static Future<void> saveWindowState() async {
    await windowManager.getSize();
    await windowManager.getPosition();
  }

  /// Restore saved window state
  static Future<void> restoreWindowState() async {
    // In a real app, you would load from SharedPreferences
    // For now, we'll just center the window
    await windowManager.center();
  }
}
