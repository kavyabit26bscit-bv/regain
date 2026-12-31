import 'package:material_ui/material_ui.dart';

import '../models/recovery_step.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class ChecklistStepCard extends StatefulWidget {
  const ChecklistStepCard({
    super.key,
    required this.step,
    required this.stepNumber,
    required this.onToggle,
  });

  final RecoveryStep step;
  final int stepNumber;
  final VoidCallback onToggle;

  @override
  State<ChecklistStepCard> createState() => _ChecklistStepCardState();
}

class _ChecklistStepCardState extends State<ChecklistStepCard> {
  bool _showTip = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final done = widget.step.isCompleted;

    final cardBg = done
        ? (isDark
            ? AppTheme.royalBlue.withValues(alpha: 0.14)
            : AppTheme.iceBlue.withValues(alpha: 0.78))
        : (theme.cardTheme.color ?? colors.surface);

    final borderColor = done
        ? colors.primary.withValues(alpha: isDark ? 0.55 : 0.45)
        : colors.outlineVariant.withValues(alpha: isDark ? 0.8 : 0.9);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: done ? 1.5 : 1.1,
        ),
        boxShadow: done
            ? null
            : [
                BoxShadow(
                  color: AppTheme.obsidian.withValues(alpha: isDark ? 0.22 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: widget.onToggle,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Animated numbered / checked badge
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutBack,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: done
                        ? colors.primary
                        : (isDark
                            ? AppTheme.obsidian
                            : colors.surfaceContainerHighest),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done
                          ? colors.primary
                          : colors.outline.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: done
                        ? const Icon(
                            Icons.check_rounded,
                            key: ValueKey<String>('done'),
                            size: 19,
                            color: AppTheme.pureWhite,
                          )
                        : Text(
                            '${widget.stepNumber}',
                            key: ValueKey<String>('num_${widget.stepNumber}'),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppTheme.pureWhite
                                  : AppTheme.obsidian,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.step.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: done
                                    ? colors.onSurfaceVariant
                                    : colors.onSurface,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                          ),
                          if (widget.step.isCritical && !done) ...[
                            const SizedBox(width: 6),
                            const StatusBadge(
                              label: 'Key step',
                              color: AppTheme.warning,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.step.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (widget.step.matchReason.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                widget.step.matchReason,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 12.5,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  done
                                      ? 'Completed'
                                      : '~${widget.step.estimatedMinutes} min',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: done
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.step.tip.isNotEmpty)
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => setState(() => _showTip = !_showTip),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _showTip
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.lightbulb_outline_rounded,
                                      size: 15,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      _showTip ? 'Hide tip' : 'Show tip',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (_showTip && widget.step.tip.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.obsidian.withValues(alpha: 0.7)
                                : AppTheme.pureWhite,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: colors.primary.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.tips_and_updates_outlined,
                                size: 15,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.step.tip,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.38,
                                    fontSize: 12.5,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
