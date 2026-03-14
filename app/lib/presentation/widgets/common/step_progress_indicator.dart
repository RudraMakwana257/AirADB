import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../../core/errors/exceptions.dart';

class StepProgressIndicator extends StatelessWidget {
  final AdbConnectionState currentState;

  const StepProgressIndicator({super.key, required this.currentState});

  @override
  Widget build(BuildContext context) {
    if (currentState == AdbConnectionState.idle ||
        currentState == AdbConnectionState.connected ||
        currentState == AdbConnectionState.error) {
      return const SizedBox.shrink();
    }

    final steps = [
      _ProgressStep(
        state: AdbConnectionState.checkingAdb,
        label: 'Checking ADB',
        icon: Icons.search,
      ),
      _ProgressStep(
        state: AdbConnectionState.detectingDevice,
        label: 'Detecting Device',
        icon: Icons.usb,
      ),
      _ProgressStep(
        state: AdbConnectionState.activatingTcpIp,
        label: 'Activating TCP/IP',
        icon: Icons.settings_input_composite,
      ),
      _ProgressStep(
        state: AdbConnectionState.detectingIp,
        label: 'Detecting IP',
        icon: Icons.router,
      ),
      _ProgressStep(
        state: AdbConnectionState.connecting,
        label: 'Connecting',
        icon: Icons.wifi,
      ),
      _ProgressStep(
        state: AdbConnectionState.verifying,
        label: 'Verifying',
        icon: Icons.verified_user,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connection Progress',
            style: AppTextStyles.subtitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (index) {
              final step = steps[index];
              final isCompleted = _isCompleted(step.state);
              final isActive = currentState == step.state;
              final isLast = index == steps.length - 1;

              return Expanded(
                child: Row(
                  children: [
                    _buildStepIcon(step.icon, isCompleted, isActive),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: isCompleted
                              ? AppColors.success
                              : AppColors.border,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Text(
              currentState.displayName,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.connecting,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isCompleted(AdbConnectionState stepState) {
    const states = AdbConnectionState.values;
    final currentIndex = states.indexOf(currentState);
    final stepIndex = states.indexOf(stepState);
    return currentIndex > stepIndex;
  }

  Widget _buildStepIcon(IconData icon, bool isCompleted, bool isActive) {
    Color bgColor;
    Color iconColor;

    if (isCompleted) {
      bgColor = AppColors.success.withValues(alpha: 0.2);
      iconColor = AppColors.success;
    } else if (isActive) {
      bgColor = AppColors.connecting.withValues(alpha: 0.2);
      iconColor = AppColors.connecting;
    } else {
      bgColor = AppColors.textTertiary.withValues(alpha: 0.1);
      iconColor = AppColors.textTertiary;
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border:
            isActive ? Border.all(color: AppColors.connecting, width: 2) : null,
      ),
      child: Icon(isCompleted ? Icons.check : icon, size: 16, color: iconColor),
    );
  }
}

class _ProgressStep {
  final AdbConnectionState state;
  final String label;
  final IconData icon;

  _ProgressStep({required this.state, required this.label, required this.icon});
}
