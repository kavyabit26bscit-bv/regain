import 'package:material_ui/material_ui.dart';

import '../models/platform_template.dart';

class PlatformAvatar extends StatelessWidget {
  const PlatformAvatar({
    super.key,
    required this.platform,
    this.size = 46,
    this.iconSize = 24,
  });

  final PlatformTemplate platform;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final accent = platform.accentColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.45 : 0.22),
        ),
      ),
      child: Icon(
        platform.icon,
        size: iconSize,
        color: isDark ? Color.lerp(accent, Colors.white, 0.35) : accent,
      ),
    );
  }
}
