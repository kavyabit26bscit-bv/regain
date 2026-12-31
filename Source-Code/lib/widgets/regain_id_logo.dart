import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class RegainIdLogo extends StatelessWidget {
  const RegainIdLogo({
    super.key,
    this.size = 96,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            AppTheme.deepBlue,
            AppTheme.electricBlue,
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppTheme.pureWhite.withValues(alpha: 0.28),
          width: size * 0.022,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppTheme.royalBlue.withValues(alpha: 0.45),
                  blurRadius: size * 0.36,
                  spreadRadius: size * 0.02,
                  offset: Offset(0, size * 0.08),
                ),
                BoxShadow(
                  color: AppTheme.obsidian.withValues(alpha: 0.5),
                  blurRadius: size * 0.22,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _RegainIdMarkPainter(),
      ),
    );
  }
}

class _RegainIdMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer white shield path
    final shield = Path()
      ..moveTo(w * 0.50, h * 0.17)
      ..lineTo(w * 0.77, h * 0.27)
      ..cubicTo(w * 0.77, h * 0.53, w * 0.69, h * 0.72, w * 0.50, h * 0.83)
      ..cubicTo(w * 0.31, h * 0.72, w * 0.23, h * 0.53, w * 0.23, h * 0.27)
      ..close();

    final shieldFill = Paint()
      ..color = AppTheme.pureWhite
      ..style = PaintingStyle.fill;
    canvas.drawPath(shield, shieldFill);

    // Inner obsidian/blue cutout shield for sharp layered contrast
    final innerShield = Path()
      ..moveTo(w * 0.50, h * 0.25)
      ..lineTo(w * 0.69, h * 0.32)
      ..cubicTo(w * 0.69, h * 0.51, w * 0.63, h * 0.65, w * 0.50, h * 0.74)
      ..cubicTo(w * 0.37, h * 0.65, w * 0.31, h * 0.51, w * 0.31, h * 0.32)
      ..close();

    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.obsidian,
          Color(0xFF0F2557),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    canvas.drawPath(innerShield, innerPaint);

    // Identity recovery checkmark stroke in crisp white + electric blue tip accent
    final checkPath = Path()
      ..moveTo(w * 0.40, h * 0.50)
      ..lineTo(w * 0.47, h * 0.58)
      ..lineTo(w * 0.61, h * 0.41);

    final checkPaint = Paint()
      ..color = AppTheme.pureWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(checkPath, checkPaint);

    // Small glowing blue ID recovery dot above the shield notch
    final dotPaint = Paint()
      ..color = const Color(0xFF60A5FA)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.61, h * 0.41), w * 0.032, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
