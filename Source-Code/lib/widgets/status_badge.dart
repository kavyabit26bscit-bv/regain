import 'package:material_ui/material_ui.dart';

import '../models/recovery_case.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory StatusBadge.forStatus(CaseStatus status) {
    return switch (status) {
      CaseStatus.needsAction => const StatusBadge(
          label: 'Needs action',
          color: AppTheme.obsidian,
          icon: Icons.priority_high_rounded,
        ),
      CaseStatus.inProgress => const StatusBadge(
          label: 'In progress',
          color: AppTheme.royalBlue,
          icon: Icons.sync_rounded,
        ),
      CaseStatus.waiting => const StatusBadge(
          label: 'Waiting review',
          color: AppTheme.warning,
          icon: Icons.schedule_rounded,
        ),
      CaseStatus.recovered => const StatusBadge(
          label: 'Recovered',
          color: AppTheme.success,
          icon: Icons.verified_rounded,
        ),
    };
  }

  factory StatusBadge.forUrgency(CaseUrgency urgency) {
    return switch (urgency) {
      CaseUrgency.normal => const StatusBadge(
          label: 'Normal',
          color: AppTheme.royalBlue,
        ),
      CaseUrgency.high => const StatusBadge(
          label: 'High',
          color: AppTheme.warning,
        ),
      CaseUrgency.critical => const StatusBadge(
          label: 'Critical',
          color: AppTheme.danger,
        ),
    };
  }

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = color == AppTheme.obsidian
        ? (isDark ? AppTheme.pureWhite : AppTheme.obsidian)
        : (isDark ? Color.lerp(color, Colors.white, 0.4)! : color);
    final bg = color == AppTheme.obsidian
        ? (isDark
            ? AppTheme.pureWhite.withValues(alpha: 0.14)
            : AppTheme.obsidian.withValues(alpha: 0.08))
        : color.withValues(alpha: isDark ? 0.22 : 0.11);
    final border = color == AppTheme.obsidian
        ? (isDark
            ? AppTheme.pureWhite.withValues(alpha: 0.28)
            : AppTheme.obsidian.withValues(alpha: 0.2))
        : color.withValues(alpha: isDark ? 0.45 : 0.24);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
