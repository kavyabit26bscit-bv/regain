import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/platform_catalog.dart';
import '../data/recovery_templates.dart';
import '../models/platform_template.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.controller,
    this.onStartPlatformRecovery,
    this.onResumeWizard,
  });

  final RegainIdController controller;
  final ValueChanged<PlatformTemplate>? onStartPlatformRecovery;
  final VoidCallback? onResumeWizard;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyTemplate(AppealTemplateItem item) async {
    await Clipboard.setData(ClipboardData(text: item.body));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.title} copied to clipboard.')),
    );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all saved cases?'),
        content: const Text(
          'This removes every recovery case, checklist progress, and note stored locally on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearAllCases();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local recovery data cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchController.text.trim().toLowerCase();

    final articles = RecoveryTemplates.guideArticles.where((article) {
      if (query.isEmpty) {
        return true;
      }
      return article.title.toLowerCase().contains(query) ||
          article.subtitle.toLowerCase().contains(query) ||
          article.category.toLowerCase().contains(query) ||
          article.points.any((point) => point.toLowerCase().contains(query));
    }).toList();

    final templates = RecoveryTemplates.appealLibrary.where((tpl) {
      if (query.isEmpty) {
        return true;
      }
      return tpl.title.toLowerCase().contains(query) ||
          tpl.scenario.toLowerCase().contains(query) ||
          tpl.body.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Guide'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => AppRoutes.openSettings(
              context,
              controller: widget.controller,
              onResumeWizard: () => widget.onResumeWizard?.call(),
              onStartPlatformRecovery: (platform) =>
                  widget.onStartPlatformRecovery?.call(platform),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search checklists, scam warnings, templates...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: colors.primaryContainer.withValues(alpha: 0.72),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primary,
                child: const Icon(
                  Icons.link_rounded,
                  color: AppTheme.pureWhite,
                ),
              ),
              title: Text(
                'Official Recovery Links',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                '${PlatformCatalog.platforms.where((p) => p.hasVerifiedHttps).length} verified HTTPS portals for supported accounts',
              ),
              trailing: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.primary,
              ),
              onTap: () => AppRoutes.openOfficialLinks(
                context,
                onStartRecovery: (platform) =>
                    widget.onStartPlatformRecovery?.call(platform),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  Icons.tips_and_updates_outlined,
                  color: colors.primary,
                ),
              ),
              title: Text(
                'Account Security Tips',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                '${widget.controller.completedSecurityTips.length} of ${RecoveryTemplates.securityTips.length} protection habits enabled',
              ),
              trailing: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.primary,
              ),
              onTap: () => AppRoutes.openSecurityTips(
                context,
                controller: widget.controller,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  Icons.history_rounded,
                  color: colors.primary,
                ),
              ),
              title: Text(
                'Recovery History',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                '${widget.controller.cases.length} tracked case${widget.controller.cases.length == 1 ? '' : 's'} & activity log',
              ),
              trailing: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.primary,
              ),
              onTap: () => AppRoutes.openRecoveryHistory(
                context,
                controller: widget.controller,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  Icons.support_agent_rounded,
                  color: colors.primary,
                ),
              ),
              title: Text(
                'Help & Support (FAQ)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                '${RecoveryTemplates.faqItems.length} answers on recovery, privacy & safety',
              ),
              trailing: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.primary,
              ),
              onTap: () => AppRoutes.openHelpSupport(
                context,
                controller: widget.controller,
                onStartPlatformRecovery: (platform) =>
                    widget.onStartPlatformRecovery?.call(platform),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Playbook & safety',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...articles.map((article) {
            final accent = article.isWarning ? AppTheme.danger : colors.primary;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                leading: CircleAvatar(
                  backgroundColor: accent.withValues(alpha: 0.14),
                  child: Icon(
                    article.isWarning
                        ? Icons.warning_amber_rounded
                        : Icons.shield_outlined,
                    color: accent,
                    size: 20,
                  ),
                ),
                title: Text(
                  article.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(article.subtitle),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                children: article.points
                    .map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                point,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(
            'Copyable appeal templates',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...templates.map(
            (tpl) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tpl.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tpl.scenario,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy template',
                          onPressed: () => _copyTemplate(tpl),
                          icon: const Icon(Icons.copy_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tpl.body,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Appearance & local data',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const <ButtonSegment<ThemeMode>>[
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: <ThemeMode>{widget.controller.themeMode},
                    onSelectionChanged: (values) =>
                        widget.controller.setThemeMode(values.first),
                  ),
                  const Divider(height: 28),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: widget.controller.notificationsEnabled,
                    onChanged: widget.controller.setNotificationsEnabled,
                    title: Text(
                      'Pending task reminders',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: const Text(
                      'Show in-app alerts for pending steps and waiting tickets',
                    ),
                  ),
                  const SizedBox(height: 6),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => AppRoutes.openProfile(
                      context,
                      controller: widget.controller,
                      onResumeWizard: () => widget.onResumeWizard?.call(),
                      onStartPlatformRecovery: (platform) =>
                          widget.onStartPlatformRecovery?.call(platform),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      child: Icon(
                        widget.controller.currentUser != null
                            ? Icons.person_rounded
                            : Icons.person_outline_rounded,
                        color: colors.primary,
                      ),
                    ),
                    title: Text(
                      widget.controller.currentUser?.fullName ?? 'Guest mode',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      widget.controller.currentUser?.email ??
                          'Sign in to save a local profile',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: TextButton(
                      onPressed: widget.controller.logout,
                      child: Text(
                        widget.controller.currentUser != null
                            ? 'Sign out'
                            : 'Sign in',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.controller.resetOnboarding,
                      icon: const Icon(Icons.slideshow_rounded, size: 18),
                      label: const Text('Replay intro tour'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.controller.loadSampleCases,
                          icon: const Icon(Icons.restore_rounded, size: 18),
                          label: const Text('Load samples'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _confirmClearAll,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.danger,
                          ),
                          icon: const Icon(Icons.delete_outline_rounded, size: 18),
                          label: const Text('Clear data'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (widget.controller.lastSavedAt != null) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_done_outlined,
                          size: 15,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Last auto-saved ${DateFormatter.relative(widget.controller.lastSavedAt!)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion} · ${AppConstants.packageId}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppConstants.privacyNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
