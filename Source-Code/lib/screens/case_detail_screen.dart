import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/platform_catalog.dart';
import '../models/recovery_case.dart';
import '../providers/regain_id_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/platform_avatar.dart';
import '../widgets/status_badge.dart';

class CaseDetailScreen extends StatefulWidget {
  const CaseDetailScreen({
    super.key,
    required this.controller,
    required this.caseId,
  });

  final RegainIdController controller;
  final String caseId;

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _copyText(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard.')),
    );
  }

  Future<void> _editAppealDraft(RecoveryCase item) async {
    final editController = TextEditingController(text: item.appealDraft);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit appeal message'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: editController,
            maxLines: 10,
            decoration: const InputDecoration(
              hintText: 'Customize your support appeal message...',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(editController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    editController.dispose();
    if (updated != null) {
      await widget.controller.updateAppealDraft(item.id, updated);
    }
  }

  Future<void> _addNote(String caseId) async {
    final text = _noteController.text.trim();
    if (text.isEmpty) {
      return;
    }
    await widget.controller.addNote(caseId, text);
    _noteController.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final item = widget.controller.findCaseById(widget.caseId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Case Details')),
            body: const Center(child: Text('This recovery case was deleted.')),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final platform = PlatformCatalog.byId(item.platformId);
        final percent = (item.progress * 100).round();

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(item.platformName),
              bottom: const TabBar(
                tabs: <Tab>[
                  Tab(icon: Icon(Icons.checklist_rounded), text: 'Steps'),
                  Tab(icon: Icon(Icons.mark_email_read_outlined), text: 'Appeal'),
                  Tab(icon: Icon(Icons.history_edu_rounded), text: 'Notes'),
                ],
              ),
            ),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.cardTheme.color ?? colors.surface,
                        colors.primaryContainer.withValues(alpha: 0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.22),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          PlatformAvatar(platform: platform, size: 48, iconSize: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.accountLabel,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  item.maskedHint.isNotEmpty
                                      ? '${item.maskedHint} · ${item.lockReason.label}'
                                      : item.lockReason.label,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$percent%',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: item.progress,
                          minHeight: 7,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: CaseStatus.values.map((status) {
                            final selected = item.status == status;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(status.label),
                                selected: selected,
                                onSelected: (_) => widget.controller
                                    .updateStatus(item.id, status),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildStepsTab(context, item),
                      _buildAppealTab(context, item),
                      _buildNotesTab(context, item),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepsTab(BuildContext context, RecoveryCase item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.72),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Official domain: ${item.officialDomain}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        item.remainingMinutes > 0
                            ? 'Est. ~${item.remainingMinutes} min left · Review: ${item.typicalWaitTime}'
                            : 'All steps completed · Review: ${item.typicalWaitTime}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.officialUrl.isNotEmpty)
                  IconButton(
                    tooltip: 'Copy official recovery URL',
                    onPressed: () =>
                        _copyText(item.officialUrl, 'Official recovery URL'),
                    icon: const Icon(Icons.copy_rounded, size: 19),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...item.steps.map((step) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: step.isCompleted,
                    onChanged: (_) =>
                        widget.controller.toggleStep(item.id, step.id),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  step.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    decoration: step.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              if (step.isCritical)
                                const StatusBadge(
                                  label: 'Key step',
                                  color: AppTheme.warning,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            step.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                          if (step.tip.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest
                                    .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline_rounded,
                                    size: 16,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${step.tip} (~${step.estimatedMinutes} min)',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAppealTab(BuildContext context, RecoveryCase item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ready-to-send appeal draft',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _editAppealDraft(item),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SelectableText(
                    item.appealDraft,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        _copyText(item.appealDraft, 'Appeal message'),
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy appeal message'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (item.availableMethods.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Proofs marked available',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: item.availableMethods
                        .map((method) => Chip(label: Text(method)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNotesTab(BuildContext context, RecoveryCase item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log a ticket ID or status update',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Submitted official form, ticket #48219...',
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () => _addNote(item.id),
                    icon: const Icon(Icons.add_comment_outlined, size: 18),
                    label: const Text('Add note'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Case timeline (${item.notes.length})',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (item.notes.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('No notes logged yet.'),
            ),
          )
        else
          ...item.notes.map(
            (note) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.event_note_rounded,
                    size: 18,
                    color: colors.primary,
                  ),
                ),
                title: Text(
                  note.text,
                  style: theme.textTheme.bodyMedium,
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(DateFormatter.dateTime(note.createdAt)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
