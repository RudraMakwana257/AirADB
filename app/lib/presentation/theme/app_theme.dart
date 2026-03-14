// AirADB - Theme Configuration
//
// This file contains the complete dark theme configuration with all
// color definitions, text styles, and theme data for the application.
//
// Color Palette:
// - Primary Background: #1a1a2e
// - Surface: #16213e
// - Accent: #0f3460
// - Error/Danger: #e94560

import 'package:flutter/material.dart';

/// Application theme colors
class AppColors {
  AppColors._();

  // =======================================================================
  // Primary Colors
  // =======================================================================

  /// Primary background color (#1a1a2e)
  static const Color primaryBackground = Color(0xFF1a1a2e);

  /// Surface color (#16213e)
  static const Color surface = Color(0xFF16213e);

  /// Accent color (#0f3460)
  static const Color accent = Color(0xFF0f3460);

  /// Error or danger color (#e94560)
  static const Color error = Color(0xFFe94560);

  // =======================================================================
  // Extended Color Palette
  // =======================================================================

  /// Darker background for cards and elevated surfaces
  static const Color cardBackground = Color(0xFF1f1f3d);

  /// Even darker for nested elements
  static const Color elevatedSurface = Color(0xFF252547);

  /// Border color for cards and inputs
  static const Color border = Color(0xFF2a2a4a);

  /// Subtle border for less emphasis
  static const Color subtleBorder = Color(0xFF232345);

  // =======================================================================
  // Text Colors
  // =======================================================================

  /// Primary text color (white-ish)
  static const Color textPrimary = Color(0xFFE8E8F0);

  /// Secondary text color (muted)
  static const Color textSecondary = Color(0xFFA0A0B8);

  /// Tertiary text color (dimmed)
  static const Color textTertiary = Color(0xFF707088);

  /// Text on accent backgrounds
  static const Color textOnAccent = Color(0xFFE8E8F0);

  // =======================================================================
  // State Colors
  // =======================================================================

  /// Success color (green)
  static const Color success = Color(0xFF4CAF50);

  /// Warning color (amber)
  static const Color warning = Color(0xFFFF9800);

  /// Info color (light blue)
  static const Color info = Color(0xFF2196F3);

  // =======================================================================
  // Connection State Colors
  // =======================================================================

  /// Connected state color
  static const Color connected = Color(0xFF4CAF50);

  /// Connecting/Processing state color
  static const Color connecting = Color(0xFF2196F3);

  /// Disconnected state color
  static const Color disconnected = Color(0xFF707088);

  /// Error state color
  static const Color connectionError = Color(0xFFe94560);

  // =======================================================================
  // Interactive States
  // =======================================================================

  /// Hover state for interactive elements
  static const Color hoverBackground = Color(0xFF2a2a50);

  /// Pressed/Active state
  static const Color activeBackground = Color(0xFF3a3a60);

  /// Disabled state
  static const Color disabled = Color(0xFF4a4a6a);

  /// Focus ring color
  static const Color focusRing = Color(0xFF5a5a8a);

  // =======================================================================
  // WiFi Signal Colors
  // =======================================================================

  /// Excellent signal (full bars)
  static const Color signalExcellent = Color(0xFF4CAF50);

  /// Good signal (3 bars)
  static const Color signalGood = Color(0xFF8BC34A);

  /// Fair signal (2 bars)
  static const Color signalFair = Color(0xFFFFEB3B);

  /// Poor signal (1 bar)
  static const Color signalPoor = Color(0xFFFF9800);

  /// No signal (0 bars)
  static const Color signalNone = Color(0xFF707088);

  // =======================================================================
  // Gradient definitions
  // =======================================================================

  /// Sidebar gradient
  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF16213e), Color(0xFF1a1a2e)],
  );

  /// Header gradient
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
  );

  /// Accent gradient for highlights
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0f3460), Color(0xFF1a1a2e)],
  );
}

/// Animation durations for the theme
class AppDurations {
  AppDurations._();

  /// Fast animation (150ms) for subtle interactions
  static const Duration fast = Duration(milliseconds: 150);

  /// Normal animation (200ms) for standard transitions
  static const Duration normal = Duration(milliseconds: 200);

  /// Slow animation (300ms) for major transitions
  static const Duration slow = Duration(milliseconds: 300);

  /// Very slow for page transitions (400ms)
  static const Duration pageTransition = Duration(milliseconds: 400);

  /// Toast display duration
  static const Duration toastDisplay = Duration(seconds: 3);

  /// Toast fade duration
  static const Duration toastFade = Duration(milliseconds: 250);
}

/// Animation curves for the theme
class AppCurves {
  AppCurves._();

  /// Standard ease curve
  static const Curve standard = Curves.easeInOut;

  /// Emphasis curve for buttons and interactions
  static const Curve emphasis = Curves.easeOutCubic;

  /// Deceleration curve for reveals
  static const Curve reveal = Curves.easeOutExpo;

  /// Bounce curve for notifications
  static const Curve bounce = Curves.elasticOut;

  /// Smooth curve for fades
  static const Curve smooth = Curves.easeInOutCubic;
}

/// Spacing constants based on 8px baseline grid
class AppSpacing {
  AppSpacing._();

  /// Extra small spacing (4px)
  static const double xs = 4.0;

  /// Small spacing (8px)
  static const double sm = 8.0;

  /// Medium spacing (16px)
  static const double md = 16.0;

  /// Large spacing (24px)
  static const double lg = 24.0;

  /// Extra large spacing (32px)
  static const double xl = 32.0;

  /// Extra extra large spacing (48px)
  static const double xxl = 48.0;

  /// Sidebar width (collapsed)
  static const double sidebarCollapsed = 72.0;

  /// Sidebar width (expanded)
  static const double sidebarExpanded = 240.0;

  /// Window title bar height
  static const double titleBarHeight = 40.0;

  /// Border radius small
  static const double radiusSm = 4.0;

  /// Border radius medium
  static const double radiusMd = 8.0;

  /// Border radius large
  static const double radiusLg = 12.0;

  /// Border radius extra large
  static const double radiusXl = 16.0;

  /// Border radius round
  static const double radiusRound = 999.0;
}

/// Application text styles
class AppTextStyles {
  AppTextStyles._();

  /// Display style for large headers
  static const TextStyle display = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    decoration: TextDecoration.none,
  );

  /// Headline style for section headers
  static const TextStyle headline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.25,
    decoration: TextDecoration.none,
  );

  /// Title style for card and panel headers
  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    decoration: TextDecoration.none,
  );

  /// Subtitle style for secondary headers
  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    decoration: TextDecoration.none,
  );

  /// Body text style
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
    decoration: TextDecoration.none,
  );

  /// Body text style (secondary)
  static const TextStyle bodySecondary = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.5,
    decoration: TextDecoration.none,
  );

  /// Caption style for small text
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    decoration: TextDecoration.none,
  );

  /// Button text style
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    decoration: TextDecoration.none,
  );

  /// Label style for form inputs
  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
    decoration: TextDecoration.none,
  );

  /// Monospace style for logs and code
  static const TextStyle monospace = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    fontFamily: 'monospace',
    color: AppColors.textPrimary,
    height: 1.4,
    decoration: TextDecoration.none,
  );
}

/// Application theme data
class AppTheme {
  AppTheme._();

  /// Get the dark theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.primaryBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: AppColors.textOnAccent,
        onSecondary: AppColors.textOnAccent,
        onSurface: AppColors.textPrimary,
        onError: AppColors.textOnAccent,
      ),
      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.title,
      ),
      // Card theme
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      // Elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.textOnAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      // Text button theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      // Outlined button theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.elevatedSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: AppTextStyles.label,
        hintStyle: AppTextStyles.bodySecondary,
      ),
      // Divider theme
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      // Icon theme
      iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 24),
      // Tooltip theme
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.elevatedSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: AppColors.border),
        ),
        textStyle: AppTextStyles.caption,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      // Progress indicator theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
        linearTrackColor: AppColors.border,
        circularTrackColor: AppColors.border,
      ),
      // Snackbar theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.elevatedSurface,
        contentTextStyle: AppTextStyles.body,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      // Dialog theme
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        titleTextStyle: AppTextStyles.title,
        contentTextStyle: AppTextStyles.body,
      ),
      // Scrollbar theme
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.border),
        radius: const Radius.circular(AppSpacing.radiusRound),
        thickness: WidgetStateProperty.all(8),
      ),
    );
  }
}

/// Box shadows for the theme
class AppShadows {
  AppShadows._();

  /// Subtle shadow for cards
  static List<BoxShadow> get card => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  /// Elevated shadow for dropdowns and modals
  static List<BoxShadow> get elevated => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  /// Strong shadow for floating elements
  static List<BoxShadow> get floating => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  /// Inner shadow for input fields (achieved through custom painting)
  static List<BoxShadow> get inner => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];
}
