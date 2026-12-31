import 'package:material_ui/material_ui.dart';

import '../models/recovery_case.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/case_card.dart';

class CasesScreen extends StatefulWidget {
  const CasesScreen({
    super.key,
    required this.controller,
    required this.onStartRecovery,
  });

  final RegainIdController controller;
  final VoidCallback onStartRecovery;

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  final TextEditingController _searchController = TextEditingController();
  CaseStatus? _filterStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RecoveryCase> get _filteredCases {
    final query = _searchController.text.trim().toLowerCase();
    return widget.controller.cases.where((item) {
      if (_filterStatus != null && item.status != _filterStatus) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.platformName.toLowerCase().contains(query) ||
          item.accountLabel.toLowerCase().contains(query) ||
          item.maskedHint.toLowerCase().contains(query) ||
          item.lockReason.label.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _confirmDelete(RecoveryCase item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete recovery case?'),
        content: Text(
          'Remove "${item.platformName} – ${item.accountLabel}" and its notes from this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteCase(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cases = _filteredCases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Cases'),
        actions: [
          IconButton(
            tooltip: 'Recovery history',
            onPressed: () => AppRoutes.openRecoveryHistory(
              context,
              controller: widget.controller,
            ),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'New recovery case',
            onPressed: widget.onStartRecovery,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search cases by platform or label...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('All (${widget.controller.cases.length})'),
                    selected: _filterStatus == null,
                    onSelected: (_) => setState(() => _filterStatus = null),
                  ),
                ),
                ...CaseStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _filterStatus == status,
                      onSelected: (_) => setState(() => _filterStatus = status),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: cases.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.folder_off_outlined,
                            size: 46,
                            color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.controller.cases.isEmpty
                                ? 'No recovery cases yet'
                                : 'No matching cases',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.controller.cases.isEmpty
                                ? 'Tap Recover to build a personalized checklist and appeal draft.'
                                : 'Try clearing your search or status filter.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: widget.onStartRecovery,
                            icon: const Icon(Icons.add_moderator_rounded),
                            label: const Text('Start recovery'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: cases.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = cases[index];
                      return CaseCard(
                        recoveryCase: item,
                        onTap: () => AppRoutes.openCaseDetail(
                          context,
                          controller: widget.controller,
                          caseId: item.id,
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'delete') {
                              _confirmDelete(item);
                            } else {
                              widget.controller.updateStatus(
                                item.id,
                                CaseStatus.fromName(action),
                              );
                            }
                          },
                          itemBuilder: (_) => <PopupMenuEntry<String>>[
                            ...CaseStatus.values.map(
                              (status) => PopupMenuItem<String>(
                                value: status.name,
                                child: Text('Mark ${status.label}'),
                              ),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Text('Delete case'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
