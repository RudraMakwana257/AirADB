// WiFi Signal Strength Icon Components for AirADB
//
// This file provides animated signal strength icon components that display
// WiFi quality visually with different levels and animations.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Signal strength levels (0-4)
enum SignalStrength {
  /// No signal
  none(0),

  /// Very weak signal (1 bar)
  poor(1),

  /// Weak signal (2 bars)
  fair(2),

  /// Good signal (3 bars)
  good(3),

  /// Excellent signal (4 bars)
  excellent(4);

  final int value;
  const SignalStrength(this.value);
}

/// Animated WiFi signal strength icon
class WifiSignalStrength extends StatefulWidget {
  /// Signal strength level
  final SignalStrength strength;

  /// Size of the icon
  final double size;

  /// Whether to show animation
  final bool animated;

  /// Color of the icon (defaults to theme color)
  final Color? color;

  const WifiSignalStrength({
    super.key,
    required this.strength,
    this.size = 24,
    this.animated = true,
    this.color,
  });

  @override
  State<WifiSignalStrength> createState() => _WifiSignalStrengthState();
}

class _WifiSignalStrengthState extends State<WifiSignalStrength>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    if (widget.animated && widget.strength != SignalStrength.none) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(WifiSignalStrength oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.strength != widget.strength) {
      if (widget.animated && widget.strength != SignalStrength.none) {
        if (!_animationController.isAnimating) {
          _animationController.repeat(reverse: true);
        }
      } else {
        _animationController.stop();
        _animationController.reset();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getColor() {
    if (widget.color != null) return widget.color!;

    switch (widget.strength) {
      case SignalStrength.excellent:
        return AppColors.signalExcellent;
      case SignalStrength.good:
        return AppColors.signalGood;
      case SignalStrength.fair:
        return AppColors.signalFair;
      case SignalStrength.poor:
        return AppColors.signalPoor;
      case SignalStrength.none:
        return AppColors.signalNone;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.animated && widget.strength != SignalStrength.none
              ? _pulseAnimation.value
              : 1.0,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _WifiSignalPainter(
              strength: widget.strength,
              color: _getColor(),
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for WiFi signal
class _WifiSignalPainter extends CustomPainter {
  final SignalStrength strength;
  final Color color;

  _WifiSignalPainter({required this.strength, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height * 0.9);
    final maxRadius = size.width * 0.45;

    // Draw arcs from largest to smallest
    for (int i = 4; i >= 1; i--) {
      if (strength.value >= i) {
        paint.color = color;
      } else {
        paint.color = color.withValues(alpha: 0.2);
      }

      final radius = maxRadius * (i / 4);
      final startAngle = -135 * (3.14159 / 180); // -135 degrees in radians
      final sweepAngle = -90 * (3.14159 / 180); // -90 degrees in radians

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint..strokeWidth = size.width * 0.08,
      );
    }

    // Draw the dot at the bottom
    paint.style = PaintingStyle.fill;
    if (strength != SignalStrength.none) {
      paint.color = color;
    } else {
      paint.color = color.withValues(alpha: 0.2);
    }
    canvas.drawCircle(center, size.width * 0.06, paint);
  }

  @override
  bool shouldRepaint(covariant _WifiSignalPainter oldDelegate) {
    return oldDelegate.strength != strength || oldDelegate.color != color;
  }
}

/// WiFi icon with signal strength badge
class WifiConnectionIndicator extends StatelessWidget {
  final bool isConnected;
  final SignalStrength strength;
  final double size;

  const WifiConnectionIndicator({
    super.key,
    required this.isConnected,
    required this.strength,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: isConnected
                ? AppColors.connected.withValues(alpha: 0.1)
                : AppColors.disconnected.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: isConnected
                  ? AppColors.connected.withValues(alpha: 0.3)
                  : AppColors.disconnected.withValues(alpha: 0.3),
            ),
          ),
          child: Icon(
            isConnected ? Icons.wifi : Icons.wifi_off,
            color: isConnected ? AppColors.connected : AppColors.disconnected,
            size: size * 0.5,
          ),
        ),
        if (isConnected)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _getStrengthColor(),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryBackground,
                  width: 2,
                ),
              ),
              child: WifiSignalStrength(
                strength: strength,
                size: 12,
                animated: false,
              ),
            ),
          ),
      ],
    );
  }

  Color _getStrengthColor() {
    switch (strength) {
      case SignalStrength.excellent:
        return AppColors.signalExcellent;
      case SignalStrength.good:
        return AppColors.signalGood;
      case SignalStrength.fair:
        return AppColors.signalFair;
      case SignalStrength.poor:
        return AppColors.signalPoor;
      case SignalStrength.none:
        return AppColors.signalNone;
    }
  }
}
