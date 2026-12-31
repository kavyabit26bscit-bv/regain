import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../theme/app_theme.dart';
import '../widgets/regain_id_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2200),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _ringScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _progress;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
    );
    _ringScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.90, curve: Curves.easeOutCubic),
    );
    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 0.78, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 1.0, curve: Curves.easeInOutCubic),
    );

    _controller.forward();
    _timer = Timer(widget.duration, _finish);
  }

  void _finish() {
    if (_completed || !mounted) {
      return;
    }
    _completed = true;
    _timer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Scaffold(
        backgroundColor: AppTheme.obsidian,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Ambient midnight-blue radial glow behind logo
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.14),
                  radius: 0.95,
                  colors: [
                    AppTheme.royalBlue.withValues(alpha: 0.34),
                    const Color(0xFF0F2044).withValues(alpha: 0.55),
                    AppTheme.obsidian,
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
            // Decorative concentric geometric rings
            AnimatedBuilder(
              animation: _ringScale,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SplashRingsPainter(progress: _ringScale.value),
                );
              },
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: const RegainIdLogo(size: 108),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            Text.rich(
                              const TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Regain',
                                    style: TextStyle(
                                      color: AppTheme.pureWhite,
                                      fontSize: 38,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1.1,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'ID',
                                    style: TextStyle(
                                      color: AppTheme.electricBlue,
                                      fontSize: 38,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.6,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Recover locked accounts safely',
                              style: TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    // Minimal animated loading bar
                    AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) {
                        return SizedBox(
                          width: 148,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: _progress.value,
                              minHeight: 4,
                              backgroundColor:
                                  AppTheme.pureWhite.withValues(alpha: 0.14),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.electricBlue,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 13,
                          color: AppTheme.pureWhite.withValues(alpha: 0.55),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'OFFLINE-FIRST  •  ${AppConstants.appName.toUpperCase()} v${AppConstants.appVersion}',
                          style: TextStyle(
                            color: AppTheme.pureWhite.withValues(alpha: 0.55),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashRingsPainter extends CustomPainter {
  const _SplashRingsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final baseRadius = size.shortestSide * 0.24;

    final innerPaint = Paint()
      ..color = AppTheme.electricBlue.withValues(alpha: 0.18 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final outerPaint = Paint()
      ..color = AppTheme.pureWhite.withValues(alpha: 0.08 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, baseRadius * (0.8 + 0.35 * progress), innerPaint);
    canvas.drawCircle(center, baseRadius * (1.05 + 0.58 * progress), outerPaint);
    canvas.drawCircle(center, baseRadius * (1.30 + 0.85 * progress), outerPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashRingsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
