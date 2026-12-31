import 'package:material_ui/material_ui.dart';

import '../data/recovery_templates.dart';
import '../models/lock_reason.dart';
import '../theme/app_theme.dart';

class ProblemInstructionsScreen extends StatefulWidget {
  const ProblemInstructionsScreen({
    super.key,
    required this.initialReason,
    required this.onStartRecovery,
  });

  final LockReason initialReason;
  final ValueChanged<LockReason> onStartRecovery;

  @override
  State<ProblemInstructionsScreen> createState() =>
      _ProblemInstructionsScreenState();
}

class _ProblemInstructionsScreenState extends State<ProblemInstructionsScreen> {
  late LockReason _selectedReason;

  @override
  void initState() {
    super.initState();
    _selectedReason = widget.initialReason;
  }

  Color _accentFor(LockReason reason) {
    return switch (reason) {
      LockReason.compromisedAccount => AppTheme.danger,
      LockReason.lockedAccount => AppTheme.warning,
      LockReason.disabledAppeal => AppTheme.obsidian,
      _ => AppTheme.royalBlue,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final guide = RecoveryTemplates.simpleGuideFor(_selectedReason);
    final accent = _accentFor(_selectedReason);
    final isDark = theme.brightness == Brightness.dark;
    final fg = accent == AppTheme.obsidian
        ? (isDark ? AppTheme.pureWhite : AppTheme.obsidian)
        : (isDark ? Color.lerp(accent, Colors.white, 0.35)! : accent);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Recovery Guide'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Horizontal problem switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: LockReason.values.map((reason) {
                final selected = reason == _selectedReason;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(reason.shortLabel),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedReason = reason),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Problem Header Card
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
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        _selectedReason.icon,
                        color: AppTheme.pureWhite,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedReason.label,
                            style: const TextStyle(
                              color: AppTheme.pureWhite,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _HeaderPill(
                                icon: Icons.schedule_rounded,
                                label: guide.estimatedTime,
                              ),
                              _HeaderPill(
                                icon: Icons.priority_high_rounded,
                                label: '${_selectedReason.recommendedUrgency} urgency',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _selectedReason.description,
                  style: const TextStyle(
                    color: Color(0xFFDBEAFE),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Follow these ${guide.steps.length} simple steps',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ...guide.steps.asMap().entries.map((entry) {
            final number = entry.key + 1;
            final step = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: accent.withValues(alpha: isDark ? 0.45 : 0.24),
                        ),
                      ),
                      child: Text(
                        '$number',
                        style: TextStyle(
                          color: fg,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            step.summary,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          // Quick Safety Tip Banner
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: colors.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick tip',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        guide.quickTip,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.38,
                          fontSize: 12.8,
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
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onStartRecovery(_selectedReason);
              },
              icon: const Icon(Icons.add_moderator_rounded, size: 19),
              label: const Text(
                'Start guided recovery plan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF93C5FD)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
