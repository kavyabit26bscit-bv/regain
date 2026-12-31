import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/platform_catalog.dart';
import '../models/recovery_case.dart';
import '../providers/regain_id_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/checklist_step_card.dart';
import '../widgets/platform_avatar.dart';
import '../widgets/recovery_progress_bar.dart';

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
  String _stepFilter = 'all'; // 'all', 'remaining', 'done'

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
                      RecoveryProgressBar(
                        progress: item.progress,
                        height: 9,
                        subtitle:
                            '${item.completedStepsCount} of ${item.totalStepsCount} tasks completed',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.cloud_done_outlined,
                            size: 14,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Auto-saved · Updated ${DateFormatter.relative(item.updatedAt)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
    final doneCount = item.completedStepsCount;
    final totalCount = item.totalStepsCount;
    final percent = (item.progress * 100).round();
    final allDone = totalCount > 0 && doneCount == totalCount;

    final statusMessage = allDone
        ? 'All steps completed — great work!'
        : doneCount == 0
            ? 'Tap any step below to mark it complete'
            : percent >= 65
                ? 'Almost there! Finish the final steps'
                : 'Keep going — you are making steady progress';

    final indexedSteps = item.steps.asMap().entries.where((entry) {
      if (_stepFilter == 'remaining') {
        return !entry.value.isCompleted;
      }
      if (_stepFilter == 'done') {
        return entry.value.isCompleted;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // Attractive Circular Checklist Progress Card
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
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: item.progress,
                      strokeWidth: 6,
                      backgroundColor: AppTheme.pureWhite.withValues(alpha: 0.16),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.pureWhite,
                      ),
                    ),
                    Center(
                      child: Text(
                        '$percent%',
                        style: const TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$doneCount of $totalCount steps done',
                      style: const TextStyle(
                        color: AppTheme.pureWhite,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      statusMessage,
                      style: const TextStyle(
                        color: Color(0xFFDBEAFE),
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.remainingMinutes > 0
                          ? 'Est. ~${item.remainingMinutes} min remaining · Review: ${item.typicalWaitTime}'
                          : 'Typical review window: ${item.typicalWaitTime}',
                      style: const TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Official Domain Verification Card
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.72),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      if (item.officialUrl.isNotEmpty)
                        SelectableText(
                          item.officialUrl,
                          maxLines: 1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                        Text(
                          'Always verify this URL before entering credentials.',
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
        const SizedBox(height: 14),
        // Filter Chips + Bulk Actions Row
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('All ($totalCount)'),
                        selected: _stepFilter == 'all',
                        onSelected: (_) => setState(() => _stepFilter = 'all'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('Left (${totalCount - doneCount})'),
                        selected: _stepFilter == 'remaining',
                        onSelected: (_) =>
                            setState(() => _stepFilter = 'remaining'),
                      ),
                    ),
                    ChoiceChip(
                      label: Text('Done ($doneCount)'),
                      selected: _stepFilter == 'done',
                      onSelected: (_) => setState(() => _stepFilter = 'done'),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Checklist actions',
              onSelected: (value) {
                if (value == 'complete_all') {
                  widget.controller.markAllSteps(item.id, completed: true);
                } else if (value == 'reset_all') {
                  widget.controller.markAllSteps(item.id, completed: false);
                }
              },
              itemBuilder: (_) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'complete_all',
                  child: Text('Mark all completed'),
                ),
                PopupMenuItem<String>(
                  value: 'reset_all',
                  child: Text('Reset checklist'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (allDone) ...[
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.celebration_rounded, color: colors.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Checklist complete! Save your support ticket ID in Notes if waiting for a reply.',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (indexedSteps.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Text(
                _stepFilter == 'done'
                    ? 'No steps completed yet. Tap a step under "All" to check it off.'
                    : 'Every step is completed!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...indexedSteps.map(
            (entry) => ChecklistStepCard(
              step: entry.value,
              stepNumber: entry.key + 1,
              onToggle: () => widget.controller.toggleStep(
                item.id,
                entry.value.id,
              ),
            ),
          ),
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
