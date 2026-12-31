import 'package:material_ui/material_ui.dart';

import '../data/platform_catalog.dart';
import '../models/recovery_case.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/case_card.dart';
import '../widgets/platform_avatar.dart';

class _HistoryActivityItem {
  const _HistoryActivityItem({
    required this.recoveryCase,
    required this.text,
    required this.timestamp,
  });

  final RecoveryCase recoveryCase;
  final String text;
  final DateTime timestamp;
}

class RecoveryHistoryScreen extends StatefulWidget {
  const RecoveryHistoryScreen({
    super.key,
    required this.controller,
  });

  final RegainIdController controller;

  @override
  State<RecoveryHistoryScreen> createState() => _RecoveryHistoryScreenState();
}

class _RecoveryHistoryScreenState extends State<RecoveryHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _viewMode = 'timeline'; // 'timeline' or 'cases'
  String _caseFilter = 'all'; // 'all', 'recovered', 'active'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_HistoryActivityItem> _buildTimeline(
    List<RecoveryCase> cases,
    String query,
  ) {
    final items = <_HistoryActivityItem>[];
    for (final c in cases) {
      for (final note in c.notes) {
        final item = _HistoryActivityItem(
          recoveryCase: c,
          text: note.text,
          timestamp: note.createdAt,
        );
        if (query.isEmpty ||
            c.platformName.toLowerCase().contains(query) ||
            c.accountLabel.toLowerCase().contains(query) ||
            note.text.toLowerCase().contains(query)) {
          items.add(item);
        }
      }
    }
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  List<RecoveryCase> _buildFilteredCases(
    List<RecoveryCase> cases,
    String query,
  ) {
    final list = cases.where((item) {
      if (_caseFilter == 'recovered' && item.status != CaseStatus.recovered) {
        return false;
      }
      if (_caseFilter == 'active' && item.status == CaseStatus.recovered) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.platformName.toLowerCase().contains(query) ||
          item.accountLabel.toLowerCase().contains(query) ||
          item.maskedHint.toLowerCase().contains(query) ||
          item.status.label.toLowerCase().contains(query);
    }).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  String _dayHeading(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final local = date.toLocal();
    final target = DateTime(local.year, local.month, local.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) {
      return 'Today';
    }
    if (diff == 1) {
      return 'Yesterday';
    }
    return DateFormatter.shortDate(local);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final query = _searchController.text.trim().toLowerCase();
        final allCases = widget.controller.cases;
        final totalEvents = allCases.fold<int>(
          0,
          (sum, item) => sum + item.notes.length,
        );
        final timeline = _buildTimeline(allCases, query);
        final historyCases = _buildFilteredCases(allCases, query);

        return Scaffold(
          appBar: AppBar(title: const Text('Recovery History')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Summary Header Card
              Container(
                padding: const EdgeInsets.all(20),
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
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.electricBlue.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          color: Color(0xFF93C5FD),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'RECOVERY ARCHIVE',
                          style: TextStyle(
                            color: Color(0xFFBFDBFE),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryStat(
                            value: '${allCases.length}',
                            label: 'Total cases',
                          ),
                        ),
                        Expanded(
                          child: _SummaryStat(
                            value: '${widget.controller.recoveredCasesCount}',
                            label: 'Recovered',
                          ),
                        ),
                        Expanded(
                          child: _SummaryStat(
                            value: '${widget.controller.activeCasesCount}',
                            label: 'Active',
                          ),
                        ),
                        Expanded(
                          child: _SummaryStat(
                            value: '$totalEvents',
                            label: 'Events',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search history, accounts, or ticket notes...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 14),
              SegmentedButton<String>(
                segments: const <ButtonSegment<String>>[
                  ButtonSegment<String>(
                    value: 'timeline',
                    icon: Icon(Icons.timeline_rounded, size: 18),
                    label: Text('Activity log'),
                  ),
                  ButtonSegment<String>(
                    value: 'cases',
                    icon: Icon(Icons.folder_copy_outlined, size: 18),
                    label: Text('All cases'),
                  ),
                ],
                selected: <String>{_viewMode},
                onSelectionChanged: (values) =>
                    setState(() => _viewMode = values.first),
              ),
              const SizedBox(height: 16),
              if (_viewMode == 'timeline')
                _buildTimelineSection(context, timeline)
              else
                _buildCasesSection(context, historyCases, theme, colors),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineSection(
    BuildContext context,
    List<_HistoryActivityItem> timeline,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (timeline.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.history_toggle_off_rounded,
                size: 42,
                color: colors.onSurfaceVariant.withValues(alpha: 0.65),
              ),
              const SizedBox(height: 10),
              Text(
                'No history events yet',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Updates, status changes, and notes logged on your recovery cases appear here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final widgets = <Widget>[];
    String? lastHeading;

    for (final entry in timeline) {
      final heading = _dayHeading(entry.timestamp);
      if (heading != lastHeading) {
        if (lastHeading != null) {
          widgets.add(const SizedBox(height: 8));
        }
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 2),
            child: Text(
              heading,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primary,
              ),
            ),
          ),
        );
        lastHeading = heading;
      }

      final platform = PlatformCatalog.byId(entry.recoveryCase.platformId);
      widgets.add(
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => AppRoutes.openCaseDetail(
              context,
              controller: widget.controller,
              caseId: entry.recoveryCase.id,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlatformAvatar(platform: platform, size: 38, iconSize: 19),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${entry.recoveryCase.platformName} · ${entry.recoveryCase.accountLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              DateFormatter.relative(entry.timestamp),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.text,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.38,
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
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildCasesSection(
    BuildContext context,
    List<RecoveryCase> historyCases,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _caseFilter == 'all',
              onSelected: (_) => setState(() => _caseFilter = 'all'),
            ),
            ChoiceChip(
              label: const Text('Recovered'),
              selected: _caseFilter == 'recovered',
              onSelected: (_) => setState(() => _caseFilter = 'recovered'),
            ),
            ChoiceChip(
              label: const Text('Active'),
              selected: _caseFilter == 'active',
              onSelected: (_) => setState(() => _caseFilter = 'active'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (historyCases.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Text(
                'No cases match this filter.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...historyCases.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CaseCard(
                recoveryCase: item,
                onTap: () => AppRoutes.openCaseDetail(
                  context,
                  controller: widget.controller,
                  caseId: item.id,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFDBEAFE),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
