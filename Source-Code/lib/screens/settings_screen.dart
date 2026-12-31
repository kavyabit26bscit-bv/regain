import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/platform_template.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onResumeWizard,
    required this.onStartPlatformRecovery,
  });

  final RegainIdController controller;
  final VoidCallback onResumeWizard;
  final ValueChanged<PlatformTemplate> onStartPlatformRecovery;

  Future<void> _confirmClearAll(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: const Text(
          'This removes every recovery case, checklist progress, note, and unfinished wizard draft stored on this device. Your local login profile is kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: AppTheme.pureWhite,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearAllCases();
      await controller.clearWizardDraft();
      messenger.showSnackBar(
        const SnackBar(content: Text('Local recovery data cleared.')),
      );
    }
  }

  Future<void> _copyAppInfo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    const info = '${AppConstants.appName} v${AppConstants.appVersion}\n'
        'Package: ${AppConstants.packageId}\n'
        'Storage: Offline on-device (SharedPreferences)\n'
        'Privacy: Zero passwords, OTPs, or PINs stored.';
    await Clipboard.setData(const ClipboardData(text: info));
    messenger.showSnackBar(
      const SnackBar(content: Text('App information copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Appearance
              const _SectionHeader(title: 'Appearance'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            color: colors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Theme mode',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            controller.themeMode.name.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const <ButtonSegment<ThemeMode>>[
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text('Auto'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text('Light'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: <ThemeMode>{controller.themeMode},
                          onSelectionChanged: (values) =>
                              controller.setThemeMode(values.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Notifications
              const _SectionHeader(title: 'Notifications'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: controller.notificationsEnabled,
                      onChanged: controller.setNotificationsEnabled,
                      secondary: Icon(
                        Icons.notifications_active_outlined,
                        color: colors.primary,
                      ),
                      title: const Text(
                        'Pending task reminders',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Show alerts for unfinished steps & waiting reviews',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.restore_rounded, color: colors.primary),
                      title: const Text('Restore dismissed alerts'),
                      subtitle: const Text('Re-enable any reminders you swiped away'),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await controller.restoreDismissedNotifications();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Dismissed reminders restored.'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Privacy & Local Data
              const _SectionHeader(title: 'Privacy & data'),
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.obsidian,
                      Color(0xFF0F2557),
                      AppTheme.royalBlue,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.electricBlue.withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xFF93C5FD),
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your privacy stays on this device',
                            style: TextStyle(
                              color: AppTheme.pureWhite,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            AppConstants.privacyNotice,
                            style: TextStyle(
                              color: Color(0xFFDBEAFE),
                              fontSize: 12.2,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                child: Column(
                  children: [
                    _InfoTile(
                      icon: Icons.cloud_done_outlined,
                      label: 'Last auto-saved',
                      value: controller.lastSavedAt != null
                          ? DateFormatter.relative(controller.lastSavedAt!)
                          : 'Automatic',
                    ),
                    const Divider(height: 1),
                    const _InfoTile(
                      icon: Icons.storage_rounded,
                      label: 'Storage mode',
                      value: 'Offline on-device',
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.slideshow_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Replay intro tour'),
                      subtitle: const Text('View the 4-slide feature onboarding again'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        controller.resetOnboarding();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.dataset_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Load sample cases'),
                      subtitle: const Text('Restore demo Gmail & Instagram cases'),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await controller.loadSampleCases();
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Sample cases loaded.')),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppTheme.danger,
                      ),
                      title: const Text(
                        'Clear all recovery data',
                        style: TextStyle(
                          color: AppTheme.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Delete saved cases, notes, and drafts from this device',
                      ),
                      onTap: () => _confirmClearAll(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Account & Help
              const _SectionHeader(title: 'Account & support'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.person_outline_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Profile & user details'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openProfile(
                        context,
                        controller: controller,
                        onResumeWizard: onResumeWizard,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.link_rounded, color: colors.primary),
                      title: const Text('Official recovery websites'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openOfficialLinks(
                        context,
                        onStartRecovery: onStartPlatformRecovery,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.support_agent_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Help & Support (FAQ)'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openHelpSupport(
                        context,
                        controller: controller,
                        onStartPlatformRecovery: onStartPlatformRecovery,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // App Information
              const _SectionHeader(title: 'App information'),
              Card(
                child: Column(
                  children: [
                    const _InfoTile(
                      icon: Icons.verified_user_outlined,
                      label: 'App name',
                      value: AppConstants.appName,
                    ),
                    const Divider(height: 1),
                    const _InfoTile(
                      icon: Icons.tag_rounded,
                      label: 'Version',
                      value: AppConstants.appVersion,
                    ),
                    const Divider(height: 1),
                    const _InfoTile(
                      icon: Icons.android_rounded,
                      label: 'Package ID',
                      value: AppConstants.packageId,
                    ),
                    const Divider(height: 1),
                    const _InfoTile(
                      icon: Icons.layers_outlined,
                      label: 'Framework',
                      value: 'Flutter · Material 3',
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.copy_rounded, color: colors.primary),
                      title: const Text('Copy app info'),
                      subtitle: const Text('Copy version & privacy summary'),
                      onTap: () => _copyAppInfo(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'RegainID is an independent offline assistant and is not affiliated with Google, Apple, Microsoft, Meta, WhatsApp, or Snap Inc.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 19, color: colors.primary),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
