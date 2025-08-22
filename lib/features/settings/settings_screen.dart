import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../render_hq/consent_modal.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Privacy section
          _SectionHeader(title: 'Privacy & Data'),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.policy,
            title: 'HQ Render Consent',
            subtitle: settingsState.hasHQConsent
                ? 'Consent given for uploading images'
                : 'Consent required for HQ renders',
            trailing: settingsState.hasHQConsent
                ? TextButton(
                    onPressed: () => _resetConsent(context, ref),
                    child: const Text('Reset'),
                  )
                : null,
          ),

          const SizedBox(height: 8),

          _SettingsTile(
            icon: Icons.delete_forever,
            title: 'Delete My Data',
            subtitle: 'Remove all local preferences and cached data',
            trailing: TextButton(
              onPressed: () => _showDeleteDataDialog(context, ref),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ),

          const SizedBox(height: 24),

          // Preferences section
          _SectionHeader(title: 'Preferences'),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.vibration,
            title: 'Haptic Feedback',
            subtitle: 'Vibration on interactions',
            trailing: Switch(
              value: settingsState.hapticsEnabled,
              onChanged: (value) => ref
                  .read(settingsControllerProvider.notifier)
                  .setHapticsEnabled(value),
            ),
          ),

          const SizedBox(height: 8),

          _SettingsTile(
            icon: Icons.straighten,
            title: 'Units',
            subtitle: settingsState.useMetricUnits
                ? 'Metric (cm, mm)'
                : 'Imperial (inches)',
            trailing: Switch(
              value: settingsState.useMetricUnits,
              onChanged: (value) => ref
                  .read(settingsControllerProvider.notifier)
                  .setUseMetricUnits(value),
            ),
          ),

          const SizedBox(height: 8),

          _SettingsTile(
            icon: Icons.water_drop,
            title: 'Save with Watermark',
            subtitle: 'Add app watermark to saved images by default',
            trailing: Switch(
              value: settingsState.defaultWatermark,
              onChanged: (value) => ref
                  .read(settingsControllerProvider.notifier)
                  .setDefaultWatermark(value),
            ),
          ),

          const SizedBox(height: 24),

          // About section
          _SectionHeader(title: 'About'),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.info,
            title: 'App Version',
            subtitle: '0.1.0+1',
            onTap: () => _showAboutDialog(context),
          ),

          const SizedBox(height: 8),

          _SettingsTile(
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            subtitle: 'How we handle your data',
            onTap: () => _showPrivacyPolicy(context),
          ),

          const SizedBox(height: 8),

          _SettingsTile(
            icon: Icons.description,
            title: 'Terms of Service',
            subtitle: 'Terms and conditions',
            onTap: () => _showTermsOfService(context),
          ),
        ],
      ),
    );
  }

  void _resetConsent(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset HQ Render Consent'),
        content: const Text(
          'This will reset your consent for uploading images for HQ renders. '
          'You\'ll be asked for consent again next time you use HQ render.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ConsentModal.resetConsent();
      ref.read(settingsControllerProvider.notifier).loadSettings();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Consent reset successfully')),
        );
      }
    }
  }

  void _showDeleteDataDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete My Data'),
        content: const Text(
          'This will permanently delete all your local data including:\n\n'
          '• App preferences\n'
          '• Saved settings\n'
          '• Consent status\n'
          '• Cached images\n\n'
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete All Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(settingsControllerProvider.notifier).deleteAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data deleted successfully'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Hair Style App',
      applicationVersion: '0.1.0+1',
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.content_cut,
          color: Theme.of(context).colorScheme.onPrimary,
          size: 32,
        ),
      ),
      children: const [
        Text(
          'A professional hair styling app with AI-powered preview and rendering. '
          'Try different fade styles and get professional barber instructions.',
        ),
      ],
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'PRIVACY NOTICE\n\n'
            'Data Collection:\n'
            '• Photos are processed locally on your device\n'
            '• For HQ renders, images are sent to OpenAI API\n'
            '• No photos are stored on our servers\n\n'
            'Data Usage:\n'
            '• Images sent to OpenAI are used only for processing\n'
            '• OpenAI deletes images within 24 hours\n'
            '• App preferences are stored locally\n\n'
            'Data Sharing:\n'
            '• We do not share personal data with third parties\n'
            '• OpenAI processes images according to their privacy policy\n\n'
            'Your Rights:\n'
            '• You can delete all local data anytime\n'
            '• You can reset consent for uploads\n'
            '• You control what gets shared\n\n'
            'For questions, contact support.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'TERMS OF SERVICE\n\n'
            'Acceptance:\n'
            'By using this app, you agree to these terms.\n\n'
            'Service Description:\n'
            '• Hair style preview and AI rendering\n'
            '• Professional barber instructions\n'
            '• Style recommendations\n\n'
            'User Responsibilities:\n'
            '• Provide consent for image uploads\n'
            '• Use appropriate photos\n'
            '• Respect intellectual property\n\n'
            'Limitations:\n'
            '• Results are previews, not guarantees\n'
            '• AI processing may have variations\n'
            '• Professional barber consultation recommended\n\n'
            'Privacy:\n'
            '• See Privacy Policy for data handling\n'
            '• You control image uploads\n\n'
            'Termination:\n'
            '• You may stop using the service anytime\n'
            '• Delete all data through settings\n\n'
            'Contact support for questions.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}
