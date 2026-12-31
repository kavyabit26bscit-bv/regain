import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class RecoveryProgressBar extends StatelessWidget {
  const RecoveryProgressBar({
    super.key,
    required this.progress,
    this.completedTasks,
    this.totalTasks,
    this.title,
    this.subtitle,
    this.height = 10,
    this.showMilestones = false,
  });

  final double progress;
  final int? completedTasks;
  final int? totalTasks;
  final String? title;
  final String? subtitle;
  final double height;
  final bool showMilestones;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || completedTasks != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title ?? 'Recovery progress',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$percent%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            // Smooth animated gradient bar
            LayoutBuilder(
              builder: (context, constraints) {
                final fillWidth = constraints.maxWidth * animatedValue;
                return Container(
                  width: double.infinity,
                  height: height,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: fillWidth,
                      height: height,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.deepBlue,
                            AppTheme.royalBlue,
                            AppTheme.electricBlue,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: animatedValue > 0
                            ? [
                                BoxShadow(
                                  color: AppTheme.royalBlue
                                      .withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                );
              },
            ),
            if (showMilestones) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const <int>[0, 25, 50, 75, 100].map((mark) {
                  final reached = percent >= mark;
                  return Text(
                    '$mark%',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: reached ? FontWeight.w800 : FontWeight.w500,
                      color: reached
                          ? colors.primary
                          : colors.onSurfaceVariant.withValues(alpha: 0.65),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (subtitle != null ||
                (completedTasks != null && totalTasks != null)) ...[
              const SizedBox(height: 6),
              Text(
                subtitle ?? '$completedTasks of $totalTasks tasks completed',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
