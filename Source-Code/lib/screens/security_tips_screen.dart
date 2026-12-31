import 'package:material_ui/material_ui.dart';

import '../data/recovery_templates.dart';
import '../providers/regain_id_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/recovery_progress_bar.dart';

class SecurityTipsScreen extends StatefulWidget {
  const SecurityTipsScreen({
    super.key,
    required this.controller,
  });

  final RegainIdController controller;

  @override
  State<SecurityTipsScreen> createState() => _SecurityTipsScreenState();
}

class _SecurityTipsScreenState extends State<SecurityTipsScreen> {
  String _selectedCategory = 'All';

  IconData _iconForCategory(String category) {
    return switch (category) {
      'Authentication' => Icons.phonelink_lock_rounded,
      'Passwords' => Icons.password_rounded,
      'Recovery' => Icons.backup_outlined,
      'Phishing' => Icons.gpp_maybe_outlined,
      'Mobile' => Icons.sim_card_outlined,
      'Email' => Icons.mark_email_read_outlined,
      'Privacy' => Icons.privacy_tip_outlined,
      _ => Icons.shield_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final categories = <String>[
      'All',
      ...RecoveryTemplates.securityTips
          .map((tip) => tip.category)
          .toSet(),
    ];

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final completed = widget.controller.completedSecurityTips;
        final total = RecoveryTemplates.securityTips.length;
        final score = widget.controller.securityScore;

        final filtered = _selectedCategory == 'All'
            ? RecoveryTemplates.securityTips
            : RecoveryTemplates.securityTips
                .where((tip) => tip.category == _selectedCategory)
                .toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Account Security Tips')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Security Score Banner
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
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.pureWhite.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: Color(0xFF93C5FD),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Account Protection Score',
                                style: TextStyle(
                                  color: AppTheme.pureWhite,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '${completed.length} of $total security habits enabled',
                                style: const TextStyle(
                                  color: Color(0xFFDBEAFE),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${(score * 100).round()}%',
                          style: const TextStyle(
                            color: AppTheme.pureWhite,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Theme(
                      data: theme.copyWith(
                        colorScheme: colors.copyWith(
                          primary: AppTheme.electricBlue,
                          primaryContainer:
                              AppTheme.pureWhite.withValues(alpha: 0.18),
                        ),
                      ),
                      child: RecoveryProgressBar(
                        progress: score,
                        height: 9,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tap any tip below to mark the habit completed and strengthen your accounts.',
                      style: TextStyle(
                        color: Color(0xFFBFDBFE),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Category filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories
                      .map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 14),
              ...filtered.map((tip) {
                final done = completed.contains(tip.id);
                final isCritical = tip.impact == 'Critical';
                final accent = isCritical ? AppTheme.danger : colors.primary;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: done
                        ? (isDark
                            ? AppTheme.royalBlue.withValues(alpha: 0.14)
                            : AppTheme.iceBlue.withValues(alpha: 0.8))
                        : (theme.cardTheme.color ?? colors.surface),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: done
                          ? colors.primary.withValues(alpha: 0.5)
                          : colors.outlineVariant,
                      width: done ? 1.5 : 1.1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () =>
                          widget.controller.toggleSecurityTip(tip.id),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: done
                                    ? colors.primary
                                    : accent.withValues(
                                        alpha: isDark ? 0.22 : 0.11,
                                      ),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                done
                                    ? Icons.check_rounded
                                    : _iconForCategory(tip.category),
                                color: done ? AppTheme.pureWhite : accent,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tip.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tip.summary,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceContainerHighest,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          tip.category,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(
                                            alpha: isDark ? 0.22 : 0.1,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          tip.impact,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: accent,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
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
