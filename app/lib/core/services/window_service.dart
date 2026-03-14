import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';
import '../services/logger_service.dart';

/// Service to handle window state persistence (size and position)
class WindowService {
  static const String _keyWidth = 'window_width';
  static const String _keyHeight = 'window_height';
  static const String _keyX = 'window_x';
  static const String _keyY = 'window_y';

  static const double _defaultWidth = 1000.0;
  static const double _defaultHeight = 700.0;

  /// Private constructor
  WindowService._();

  /// Singleton instance
  static final WindowService instance = WindowService._();

  /// Initialize and restore window state
  Future<void> restoreWindowState() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final width = prefs.getDouble(_keyWidth) ?? _defaultWidth;
      final height = prefs.getDouble(_keyHeight) ?? _defaultHeight;
      final x = prefs.getDouble(_keyX);
      final y = prefs.getDouble(_keyY);

      await windowManager.setSize(Size(width, height));

      if (x != null && y != null) {
        await windowManager.setPosition(Offset(x, y));
      } else {
        await windowManager.center();
      }
    } catch (e, stack) {
      LoggerService.instance.error(
        'Failed to restore window state',
        stackTrace: stack.toString(),
      );
    }
  }

  /// Save current window state
  Future<void> saveWindowState() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final size = await windowManager.getSize();
      final position = await windowManager.getPosition();

      await prefs.setDouble(_keyWidth, size.width);
      await prefs.setDouble(_keyHeight, size.height);
      await prefs.setDouble(_keyX, position.dx);
      await prefs.setDouble(_keyY, position.dy);
    } catch (e, stack) {
      LoggerService.instance.error(
        'Failed to save window state',
        stackTrace: stack.toString(),
      );
    }
  }
}
