import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/platform_template.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/recovery_progress_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onResumeWizard,
    this.onStartPlatformRecovery,
  });

  final RegainIdController controller;
  final VoidCallback onResumeWizard;
  final ValueChanged<PlatformTemplate>? onStartPlatformRecovery;

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'ID';
    }
    final parts =
        trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _showEditNameDialog(BuildContext context) async {
    final user = controller.currentUser;
    if (user == null) {
      return;
    }
    final textController = TextEditingController(text: user.fullName);
    final updatedName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit display name'),
        content: TextField(
          controller: textController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Full name',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(textController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (updatedName == null || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final result = await controller.updateProfileName(updatedName);
    messenger.showSnackBar(SnackBar(content: Text(result.message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final user = controller.currentUser;
        final displayName = user?.fullName ?? 'Guest User';
        final displayEmail =
            user?.email ?? 'Local guest workspace (no account linked)';
        final securityPercent = (controller.securityScore * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              IconButton(
                tooltip: theme.brightness == Brightness.dark
                    ? 'Switch to light mode'
                    : 'Switch to dark mode',
                onPressed: () => controller.toggleThemeMode(
                  currentlyDark: theme.brightness == Brightness.dark,
                ),
                icon: Icon(
                  theme.brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
              if (user != null)
                IconButton(
                  tooltip: 'Edit name',
                  onPressed: () => _showEditNameDialog(context),
                  icon: const Icon(Icons.edit_outlined),
                ),
              IconButton(
                tooltip: 'Settings',
                onPressed: () => AppRoutes.openSettings(
                  context,
                  controller: controller,
                  onResumeWizard: onResumeWizard,
                  onStartPlatformRecovery: (platform) {
                    if (onStartPlatformRecovery != null) {
                      onStartPlatformRecovery!(platform);
                    } else {
                      onResumeWizard();
                    }
                  },
                ),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Profile Header Card
              Container(
                padding: const EdgeInsets.all(22),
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
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: AppTheme.electricBlue.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppTheme.obsidian,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppTheme.pureWhite.withValues(alpha: 0.55),
                              width: 2,
                            ),
                          ),
                          child: Text(
                            _initials(user?.fullName ?? ''),
                            style: const TextStyle(
                              color: AppTheme.pureWhite,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  color: AppTheme.pureWhite,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                displayEmail,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFDBEAFE),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.pureWhite
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_user_rounded,
                                      size: 13,
                                      color: Color(0xFF93C5FD),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      user != null
                                          ? 'Local offline account'
                                          : 'Guest mode',
                                      style: const TextStyle(
                                        color: AppTheme.pureWhite,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Theme(
                      data: theme.copyWith(
                        colorScheme: colors.copyWith(
                          primary: AppTheme.electricBlue,
                          primaryContainer:
                              AppTheme.pureWhite.withValues(alpha: 0.18),
                        ),
                      ),
                      child: RecoveryProgressBar(
                        progress: controller.overallProgress,
                        completedTasks: controller.totalCompletedSteps,
                        totalTasks: controller.totalStepsCount,
                        height: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Stats 2x2 Grid
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Active cases',
                      value: '${controller.activeCasesCount}',
                      icon: Icons.pending_actions_rounded,
                      color: AppTheme.royalBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Recovered',
                      value: '${controller.recoveredCasesCount}',
                      icon: Icons.verified_rounded,
                      color: AppTheme.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Tasks done',
                      value:
                          '${controller.totalCompletedSteps}/${controller.totalStepsCount}',
                      icon: Icons.checklist_rounded,
                      color: AppTheme.obsidian,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Security score',
                      value: '$securityPercent%',
                      icon: Icons.shield_outlined,
                      color: AppTheme.electricBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'User details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Full name',
                      value: displayName,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: user?.email ?? 'Not signed in',
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Member since',
                      value: user != null
                          ? DateFormatter.shortDate(user.createdAt)
                          : 'Guest session',
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.cloud_done_outlined,
                      label: 'Last auto-save',
                      value: controller.lastSavedAt != null
                          ? DateFormatter.relative(controller.lastSavedAt!)
                          : 'Automatic on every change',
                    ),
                    const Divider(height: 1),
                    const _DetailRow(
                      icon: Icons.storage_rounded,
                      label: 'Data storage',
                      value: 'Offline on this device',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Appearance',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            theme.brightness == Brightness.dark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            color: colors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              theme.brightness == Brightness.dark
                                  ? 'Dark mode active'
                                  : 'Light mode active',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const _PaletteDot(color: AppTheme.obsidian),
                          const SizedBox(width: 5),
                          const _PaletteDot(color: AppTheme.royalBlue),
                          const SizedBox(width: 5),
                          const _PaletteDot(color: AppTheme.pureWhite),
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
              Text(
                'Quick access',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.notifications_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Task notifications'),
                      subtitle: Text(
                        '${controller.unreadNotificationsCount} unread reminder${controller.unreadNotificationsCount == 1 ? '' : 's'}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openNotifications(
                        context,
                        controller: controller,
                        onResumeWizard: onResumeWizard,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.history_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Recovery history'),
                      subtitle: Text(
                        '${controller.cases.length} tracked case${controller.cases.length == 1 ? '' : 's'}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openRecoveryHistory(
                        context,
                        controller: controller,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.shield_outlined,
                        color: colors.primary,
                      ),
                      title: const Text('Security tips'),
                      subtitle: Text('$securityPercent% protection score'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openSecurityTips(
                        context,
                        controller: controller,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.support_agent_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Help & Support (FAQ)'),
                      subtitle: const Text('Common questions & troubleshooting'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openHelpSupport(
                        context,
                        controller: controller,
                        onStartPlatformRecovery: (platform) {
                          if (onStartPlatformRecovery != null) {
                            onStartPlatformRecovery!(platform);
                          } else {
                            onResumeWizard();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    controller.logout();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        user != null ? AppTheme.danger : colors.primary,
                    side: BorderSide(
                      color: (user != null ? AppTheme.danger : colors.primary)
                          .withValues(alpha: 0.45),
                    ),
                  ),
                  icon: Icon(
                    user != null ? Icons.logout_rounded : Icons.login_rounded,
                    size: 19,
                  ),
                  label: Text(
                    user != null ? 'Sign out' : 'Sign in or create account',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${AppConstants.appName} v${AppConstants.appVersion} · ${AppConstants.packageId}',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fg = color == AppTheme.obsidian
        ? (isDark ? AppTheme.pureWhite : AppTheme.obsidian)
        : (isDark ? Color.lerp(color, Colors.white, 0.35)! : color);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: isDark ? 0.18 : 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: fg),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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

class _PaletteDot extends StatelessWidget {
  const _PaletteDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
