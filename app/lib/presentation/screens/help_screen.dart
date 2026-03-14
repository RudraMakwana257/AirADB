// Help & Setup Guide Screen for AirADB
//
// This screen provides guidance on how to set up and use the application.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Setup Guide', style: AppTextStyles.headline),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.help_outline, color: AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Follow these steps to enable wireless debugging',
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSection(
            title: '1. System Requirements',
            icon: Icons.computer,
            children: [
              _buildBulletItem('Windows 10 or 11 (64-bit)'),
              _buildBulletItem('Android 7.0 (Nougat) or higher'),
              _buildBulletItem('Same WiFi or Hotspot connection'),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(
            title: '2. PC Prerequisites',
            icon: Icons.file_download_outlined,
            children: [
              _buildTextItem(
                'Ensure you have the following installed on your computer:',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildExternalLink(
                label: 'ADB Platform Tools',
                url:
                    'https://developer.android.com/studio/releases/platform-tools',
              ),
              _buildExternalLink(
                label: 'Universal ADB Drivers',
                url: 'https://adb.clockworkmod.com/',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildInfoBox(
                'Add the ADB folder to your system Environment Variables (PATH) so AirADB can find it.',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(
            title: '3. Android Device Setup',
            icon: Icons.phone_android,
            children: [
              _buildStepItem(1, 'Go to Settings > About Phone'),
              _buildStepItem(
                2,
                'Tap "Build Number" 7 times to enable Developer Options',
              ),
              _buildStepItem(3, 'Go to Settings > System > Developer Options'),
              _buildStepItem(4, 'Enable "USB Debugging"'),
              _buildStepItem(5, 'Connect your phone to PC via USB'),
              _buildStepItem(
                6,
                'Accept the "Allow USB Debugging" prompt on your phone',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(
            title: '4. Troubleshooting',
            icon: Icons.bug_report_outlined,
            children: [
              _buildTroubleItem(
                'ADB not found',
                'Install Platform Tools and check your PATH environment variable.',
              ),
              _buildTroubleItem(
                'No device found',
                'Check your USB cable and ensure USB Debugging is ON.',
              ),
              _buildTroubleItem(
                'Unauthorized',
                'Accept the permission dialog on your phone screen.',
              ),
              _buildTroubleItem(
                'Timeout',
                'Ensure both devices are on the exact same network.',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(icon, color: AppColors.connecting, size: 24),
                const SizedBox(width: AppSpacing.sm),
                Text(title, style: AppTextStyles.subtitle),
              ],
            ),
          ),
          const Divider(height: 1),
          Material(
            color: AppColors.cardBackground,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(AppSpacing.radiusLg),
              bottomRight: Radius.circular(AppSpacing.radiusLg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, size: 6, color: AppColors.textTertiary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.bodySecondary)),
        ],
      ),
    );
  }

  Widget _buildStepItem(int step, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            child: Text(
              step.toString(),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textOnAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
  }

  Widget _buildTextItem(String text) {
    return Text(text, style: AppTextStyles.body);
  }

  Widget _buildExternalLink({required String label, required String url}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: InkWell(
        onTap: () => _launchUrl(url),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.link, size: 16, color: AppColors.connecting),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: AppColors.connecting,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTroubleItem(String issue, String solution) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            issue,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(solution, style: AppTextStyles.bodySecondary),
        ],
      ),
    );
  }

  Widget _buildInfoBox(String text) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.connecting),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySecondary.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Text('Need more help?', style: AppTextStyles.bodySecondary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'rudramakwana.dev@gmail.com',
            style: AppTextStyles.body.copyWith(
              color: AppColors.connecting,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            AppConstants.copyright,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
