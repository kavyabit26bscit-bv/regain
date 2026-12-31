import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
    required this.onResumeWizard,
  });

  final RegainIdController controller;
  final VoidCallback onResumeWizard;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'all'; // 'all', 'unread', 'urgent'

  Color _accentFor(NotificationSeverity severity) {
    return switch (severity) {
      NotificationSeverity.critical => AppTheme.danger,
      NotificationSeverity.warning => AppTheme.warning,
      NotificationSeverity.info => AppTheme.royalBlue,
    };
  }

  IconData _iconFor(AppNotification item) {
    return switch (item.target) {
      NotificationTarget.wizard => Icons.edit_note_rounded,
      NotificationTarget.securityTips => Icons.shield_outlined,
      NotificationTarget.caseDetail => switch (item.severity) {
          NotificationSeverity.critical => Icons.priority_high_rounded,
          NotificationSeverity.warning => Icons.notifications_active_outlined,
          NotificationSeverity.info => Icons.task_alt_rounded,
        },
    };
  }

  void _openNotification(AppNotification item) {
    widget.controller.markNotificationRead(item.id);
    switch (item.target) {
      case NotificationTarget.caseDetail:
        if (item.caseId != null) {
          AppRoutes.openCaseDetail(
            context,
            controller: widget.controller,
            caseId: item.caseId!,
          );
        }
      case NotificationTarget.wizard:
        Navigator.of(context).popUntil((route) => route.isFirst);
        widget.onResumeWizard();
      case NotificationTarget.securityTips:
        AppRoutes.openSecurityTips(
          context,
          controller: widget.controller,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final enabled = widget.controller.notificationsEnabled;
        final allItems = widget.controller.pendingNotifications;
        final unreadCount = widget.controller.unreadNotificationsCount;

        final filtered = allItems.where((item) {
          if (_filter == 'unread') {
            return !item.isRead;
          }
          if (_filter == 'urgent') {
            return item.severity == NotificationSeverity.critical ||
                item.severity == NotificationSeverity.warning;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Notifications'),
            actions: [
              if (allItems.isNotEmpty)
                TextButton(
                  onPressed: widget.controller.markAllNotificationsRead,
                  child: const Text('Mark read'),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Reminder Status Header
              Container(
                padding: const EdgeInsets.all(18),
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
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppTheme.electricBlue.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.pureWhite.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.notifications_active_rounded,
                            color: Color(0xFF93C5FD),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                enabled
                                    ? '$unreadCount unread reminder${unreadCount == 1 ? '' : 's'}'
                                    : 'Reminders paused',
                                style: const TextStyle(
                                  color: AppTheme.pureWhite,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                enabled
                                    ? 'Smart alerts generated from pending recovery tasks'
                                    : 'Turn reminders back on to track pending steps',
                                style: const TextStyle(
                                  color: Color(0xFFDBEAFE),
                                  fontSize: 12.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: enabled,
                          activeThumbColor: AppTheme.pureWhite,
                          activeTrackColor: AppTheme.electricBlue,
                          onChanged: widget.controller.setNotificationsEnabled,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Filter Chips
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('All (${allItems.length})'),
                              selected: _filter == 'all',
                              onSelected: (_) =>
                                  setState(() => _filter = 'all'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('Unread ($unreadCount)'),
                              selected: _filter == 'unread',
                              onSelected: (_) =>
                                  setState(() => _filter = 'unread'),
                            ),
                          ),
                          ChoiceChip(
                            label: const Text('Urgent'),
                            selected: _filter == 'urgent',
                            onSelected: (_) =>
                                setState(() => _filter = 'urgent'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Restore dismissed alerts',
                    onPressed: widget.controller.restoreDismissedNotifications,
                    icon: const Icon(Icons.restore_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!enabled)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          size: 42,
                          color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Task notifications are off',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Toggle the switch above to see reminders for pending steps, waiting tickets, and unfinished drafts.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 44,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'All caught up!',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No pending task reminders match this filter right now.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filtered.map((item) {
                  final accent = _accentFor(item.severity);
                  final fg = isDark
                      ? Color.lerp(accent, Colors.white, 0.35)!
                      : accent;
                  return Dismissible(
                    key: ValueKey<String>(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) =>
                        widget.controller.dismissNotification(item.id),
                    background: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: AppTheme.danger.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppTheme.danger,
                      ),
                    ),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: item.isRead
                          ? null
                          : (isDark
                              ? AppTheme.royalBlue.withValues(alpha: 0.12)
                              : AppTheme.iceBlue.withValues(alpha: 0.72)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: item.isRead
                              ? colors.outlineVariant
                              : colors.primary.withValues(alpha: 0.38),
                          width: item.isRead ? 1.1 : 1.4,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openNotification(item),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: accent.withValues(
                                    alpha: isDark ? 0.24 : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  _iconFor(item),
                                  color: fg,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.title,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        if (!item.isRead)
                                          Container(
                                            width: 9,
                                            height: 9,
                                            decoration: const BoxDecoration(
                                              color: AppTheme.electricBlue,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.body,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        height: 1.38,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      DateFormatter.relative(item.timestamp),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
