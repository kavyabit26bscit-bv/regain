import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/platform_catalog.dart';
import '../data/recovery_templates.dart';
import '../models/lock_reason.dart';
import '../models/platform_template.dart';
import '../models/recovery_case.dart';
import '../models/wizard_draft.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../utils/date_formatter.dart';
import '../widgets/platform_avatar.dart';

class RecoveryWizardScreen extends StatefulWidget {
  const RecoveryWizardScreen({
    super.key,
    required this.controller,
    required this.onCaseCreated,
    this.initialCategoryId,
    this.initialPlatformId,
    this.initialReasonId,
  });

  final RegainIdController controller;
  final VoidCallback onCaseCreated;
  final String? initialCategoryId;
  final String? initialPlatformId;
  final String? initialReasonId;

  @override
  State<RecoveryWizardScreen> createState() => _RecoveryWizardScreenState();
}

class _RecoveryWizardScreenState extends State<RecoveryWizardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customNameController = TextEditingController();
  final TextEditingController _accountLabelController = TextEditingController();
  final TextEditingController _maskedHintController = TextEditingController();

  int _stepIndex = 0;
  PlatformCategory? _selectedCategory;
  PlatformTemplate _selectedPlatform = PlatformCatalog.platforms.first;
  LockReason _selectedReason = LockReason.forgotPassword;
  CaseUrgency _selectedUrgency = CaseUrgency.normal;
  final Set<String> _selectedMethods = <String>{'Recovery Email'};
  bool _isSaving = false;
  bool _restoredDraft = false;
  Timer? _draftTimer;

  @override
  void initState() {
    super.initState();
    final draft = widget.controller.wizardDraft;
    final hasExplicitInitial = widget.initialCategoryId != null ||
        widget.initialPlatformId != null ||
        widget.initialReasonId != null;
    if (draft != null && !hasExplicitInitial) {
      _applyDraft(draft);
    } else {
      _applyInitialSelections();
    }
    _customNameController.addListener(_scheduleDraftSave);
    _accountLabelController.addListener(_scheduleDraftSave);
    _maskedHintController.addListener(_scheduleDraftSave);
  }

  void _applyDraft(WizardDraft draft) {
    _stepIndex = draft.stepIndex;
    _selectedPlatform = PlatformCatalog.byId(draft.platformId);
    _selectedReason = draft.lockReason;
    _selectedUrgency = draft.urgency;
    _customNameController.text = draft.customPlatformName;
    _accountLabelController.text = draft.accountLabel;
    _maskedHintController.text = draft.maskedHint;
    _selectedMethods
      ..clear()
      ..addAll(draft.availableMethods);
    _restoredDraft = true;
  }

  void _scheduleDraftSave() {
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 280), _persistDraft);
  }

  void _persistDraft() {
    final draft = WizardDraft(
      stepIndex: _stepIndex,
      platformId: _selectedPlatform.id,
      customPlatformName: _customNameController.text,
      accountLabel: _accountLabelController.text,
      maskedHint: _maskedHintController.text,
      lockReason: _selectedReason,
      urgency: _selectedUrgency,
      availableMethods: _selectedMethods.toList(),
      updatedAt: DateTime.now(),
    );
    widget.controller.saveWizardDraft(draft);
  }

  Future<void> _discardDraft() async {
    _draftTimer?.cancel();
    await widget.controller.clearWizardDraft();
    if (!mounted) {
      return;
    }
    setState(() {
      _stepIndex = 0;
      _selectedCategory = null;
      _selectedPlatform = PlatformCatalog.platforms.first;
      _selectedReason = LockReason.forgotPassword;
      _selectedUrgency = CaseUrgency.normal;
      _customNameController.clear();
      _accountLabelController.clear();
      _maskedHintController.clear();
      _selectedMethods
        ..clear()
        ..add('Recovery Email');
      _restoredDraft = false;
    });
  }

  @override
  void didUpdateWidget(covariant RecoveryWizardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.initialCategoryId != oldWidget.initialCategoryId &&
            widget.initialCategoryId != null) ||
        (widget.initialPlatformId != oldWidget.initialPlatformId &&
            widget.initialPlatformId != null) ||
        (widget.initialReasonId != oldWidget.initialReasonId &&
            widget.initialReasonId != null)) {
      setState(() {
        _stepIndex = widget.initialPlatformId != null ? 1 : 0;
        _applyInitialSelections();
      });
    }
  }

  void _applyInitialSelections() {
    if (widget.initialCategoryId != null) {
      _selectedCategory = PlatformCategory.fromName(widget.initialCategoryId);
    } else {
      _selectedCategory = null;
    }
    if (widget.initialPlatformId != null) {
      _selectedPlatform = PlatformCatalog.byId(widget.initialPlatformId!);
    }
    if (widget.initialReasonId != null) {
      _selectedReason = LockReason.fromName(widget.initialReasonId);
    }
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    _customNameController.removeListener(_scheduleDraftSave);
    _accountLabelController.removeListener(_scheduleDraftSave);
    _maskedHintController.removeListener(_scheduleDraftSave);
    _searchController.dispose();
    _customNameController.dispose();
    _accountLabelController.dispose();
    _maskedHintController.dispose();
    super.dispose();
  }

  List<PlatformTemplate> get _filteredPlatforms {
    final query = _searchController.text.trim().toLowerCase();
    return PlatformCatalog.byCategory(_selectedCategory).where((platform) {
      if (query.isEmpty) {
        return true;
      }
      return platform.name.toLowerCase().contains(query) ||
          platform.officialDomain.toLowerCase().contains(query) ||
          platform.category.label.toLowerCase().contains(query);
    }).toList();
  }

  void _nextStep() {
    if (_stepIndex == 0 && _selectedPlatform.id == 'custom') {
      if (_customNameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a name for your custom platform.')),
        );
        return;
      }
    }
    if (_stepIndex == 1) {
      _selectedUrgency = switch (_selectedReason) {
        LockReason.compromisedAccount => CaseUrgency.critical,
        LockReason.lostTwoFactor ||
        LockReason.lockedAccount ||
        LockReason.disabledAppeal ||
        LockReason.lostDeviceOrSim =>
          CaseUrgency.high,
        _ => CaseUrgency.normal,
      };
    }
    if (_stepIndex < 3) {
      setState(() => _stepIndex += 1);
      _persistDraft();
    }
  }

  void _previousStep() {
    if (_stepIndex > 0) {
      setState(() => _stepIndex -= 1);
      _persistDraft();
    }
  }

  Future<void> _submitCase() async {
    if (_isSaving) {
      return;
    }
    _draftTimer?.cancel();
    setState(() => _isSaving = true);
    try {
      final created = await widget.controller.createCase(
        platform: _selectedPlatform,
        customPlatformName: _customNameController.text,
        accountLabel: _accountLabelController.text,
        maskedHint: _maskedHintController.text,
        lockReason: _selectedReason,
        urgency: _selectedUrgency,
        availableMethods: _selectedMethods.toList(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _stepIndex = 0;
        _restoredDraft = false;
        _searchController.clear();
        _customNameController.clear();
        _accountLabelController.clear();
        _maskedHintController.clear();
        _selectedMethods
          ..clear()
          ..add('Recovery Email');
      });
      widget.onCaseCreated();
      await AppRoutes.openCaseDetail(
        context,
        controller: widget.controller,
        caseId: created.id,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const stepTitles = <String>[
      'Choose platform',
      'What happened?',
      'Account proofs',
      'Review plan',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Start Recovery'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step ${_stepIndex + 1} of 4 · ${stepTitles[_stepIndex]}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    Text(
                      '${((_stepIndex + 1) * 25)}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (_stepIndex + 1) / 4,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          if (_restoredDraft || widget.controller.wizardDraft != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_done_outlined,
                    size: 17,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.controller.wizardDraft != null
                          ? 'Progress auto-saved · ${DateFormatter.relative(widget.controller.wizardDraft!.updatedAt)}'
                          : 'Draft restored automatically',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _discardDraft,
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: slide, child: child),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(_stepIndex),
              child: _stepIndex == 0
                  ? _buildPlatformStep(context)
                  : _stepIndex == 1
                      ? _buildReasonStep(context)
                      : _stepIndex == 2
                          ? _buildDetailsStep(context)
                          : _buildReviewStep(context),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
            ),
          ),
          child: Row(
            children: [
              if (_stepIndex > 0) ...[
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : _previousStep,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isSaving
                      ? null
                      : (_stepIndex == 3 ? _submitCase : _nextStep),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: Icon(
                    _stepIndex == 3
                        ? Icons.check_circle_outline_rounded
                        : Icons.arrow_forward_rounded,
                    size: 19,
                  ),
                  label: Text(
                    _stepIndex == 3 ? 'Create recovery plan' : 'Continue',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformStep(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filtered = _filteredPlatforms;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search Google, Instagram, GitHub...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
              ),
              ...PlatformCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_selectedPlatform.id == 'custom') ...[
          TextField(
            controller: _customNameController,
            decoration: const InputDecoration(
              labelText: 'Custom platform or app name',
              hintText: 'e.g., University Portal, Steam, Spotify',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 14),
        ],
        ...filtered.map((platform) {
          final isSelected = _selectedPlatform.id == platform.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: isSelected
                  ? colors.primaryContainer.withValues(alpha: 0.65)
                  : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isSelected
                      ? colors.primary
                      : colors.outlineVariant.withValues(alpha: 0.75),
                  width: isSelected ? 2 : 1.1,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                leading: PlatformAvatar(platform: platform),
                title: Text(
                  platform.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  '${platform.officialDomain} · Typical wait: ${platform.typicalWaitTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected ? colors.primary : colors.onSurfaceVariant,
                ),
                onTap: () {
                  setState(() => _selectedPlatform = platform);
                  _scheduleDraftSave();
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildReasonStep(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why is your ${_selectedPlatform.name} account locked?',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'RegainID tailors your checklist and support appeal draft to match this scenario.',
          style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => AppRoutes.openProblemInstructions(
              context,
              reason: _selectedReason,
              onStartRecovery: (chosen) =>
                  setState(() => _selectedReason = chosen),
            ),
            icon: const Icon(Icons.menu_book_outlined, size: 17),
            label: Text('View simple steps for ${_selectedReason.shortLabel}'),
          ),
        ),
        const SizedBox(height: 8),
        ...LockReason.values.map((reason) {
          final isSelected = _selectedReason == reason;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: isSelected
                  ? colors.primaryContainer.withValues(alpha: 0.65)
                  : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isSelected
                      ? colors.primary
                      : colors.outlineVariant.withValues(alpha: 0.75),
                  width: isSelected ? 2 : 1.1,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: isSelected
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  child: Icon(
                    reason.icon,
                    color: isSelected ? colors.onPrimary : colors.onSurface,
                  ),
                ),
                title: Text(
                  reason.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(reason.description),
                trailing: Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: isSelected ? colors.primary : colors.onSurfaceVariant,
                ),
                onTap: () {
                  setState(() => _selectedReason = reason);
                  _scheduleDraftSave();
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDetailsStep(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account snapshot & proofs',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Store only non-sensitive labels or masked hints—never type passwords or OTPs.',
          style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _accountLabelController,
          decoration: const InputDecoration(
            labelText: 'Account label',
            hintText: 'e.g., Personal Gmail, Work GitHub',
            prefixIcon: Icon(Icons.badge_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _maskedHintController,
          decoration: const InputDecoration(
            labelText: 'Masked email / handle hint (optional)',
            hintText: 'e.g., k***@gmail.com or @my***shop',
            prefixIcon: Icon(Icons.alternate_email_rounded),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Urgency level',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        SegmentedButton<CaseUrgency>(
          segments: const <ButtonSegment<CaseUrgency>>[
            ButtonSegment(value: CaseUrgency.normal, label: Text('Normal')),
            ButtonSegment(value: CaseUrgency.high, label: Text('High')),
            ButtonSegment(value: CaseUrgency.critical, label: Text('Critical')),
          ],
          selected: <CaseUrgency>{_selectedUrgency},
          onSelectionChanged: (values) {
            setState(() => _selectedUrgency = values.first);
            _scheduleDraftSave();
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Which recovery proofs do you still have?',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.recoveryMethods.map((method) {
            final selected = _selectedMethods.contains(method);
            return FilterChip(
              label: Text(method),
              selected: selected,
              onSelected: (value) {
                setState(() {
                  if (value) {
                    _selectedMethods.add(method);
                  } else {
                    _selectedMethods.remove(method);
                  }
                });
                _scheduleDraftSave();
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final platformDisplayName = _selectedPlatform.id == 'custom' &&
            _customNameController.text.trim().isNotEmpty
        ? _customNameController.text.trim()
        : _selectedPlatform.name;
    final previewSteps = RecoveryTemplates.buildSteps(
      platform: _selectedPlatform,
      reason: _selectedReason,
      availableMethods: _selectedMethods.toList(),
    );
    final readiness = RecoveryTemplates.assessReadiness(
      reason: _selectedReason,
      availableMethods: _selectedMethods.toList(),
    );
    final totalMinutes = previewSteps.fold<int>(
      0,
      (sum, step) => sum + step.estimatedMinutes,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                PlatformAvatar(platform: _selectedPlatform, size: 52, iconSize: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        platformDisplayName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_selectedReason.label} · ${_selectedUrgency.label} urgency',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Official domain: ${_selectedPlatform.officialDomain}',
                        style: theme.textTheme.labelSmall?.copyWith(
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
        const SizedBox(height: 12),
        // Personalized readiness card
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.72),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: colors.primary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Personalized for ${_selectedReason.shortLabel} · ${readiness.label}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  readiness.summary,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: readiness.score,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Your personalized plan (${previewSteps.length} steps · ~$totalMinutes min)',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...previewSteps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: colors.primaryContainer,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
              ),
              title: Text(
                step.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                step.matchReason.isNotEmpty
                    ? '${step.matchReason} · ~${step.estimatedMinutes} min'
                    : '~${step.estimatedMinutes} min',
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Text(
          'A tailored appeal message draft and case notes log will be saved with this case.',
          style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
