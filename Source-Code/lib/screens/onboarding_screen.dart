import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../theme/app_theme.dart';
import '../widgets/regain_id_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onCompleted,
  });

  final VoidCallback onCompleted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.secondaryIcon,
    required this.highlights,
    required this.accentColor,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final IconData secondaryIcon;
  final List<String> highlights;
  final Color accentColor;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingSlideData> _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      badge: 'GUIDED WIZARD',
      title: 'Recover Any Locked Account',
      description:
          'Follow a calm 4-step plan tailored for Google, Apple, Instagram, GitHub, WhatsApp, PayPal, and custom services.',
      icon: Icons.add_moderator_rounded,
      secondaryIcon: Icons.apps_rounded,
      highlights: <String>[
        '12+ built-in platform playbooks',
        '6 lockout scenarios supported',
        'Custom app recovery mode',
      ],
      accentColor: AppTheme.electricBlue,
    ),
    _OnboardingSlideData(
      badge: 'SMART CHECKLISTS',
      title: 'Track Every Step & Proof',
      description:
          'Check off available recovery proofs like email, SMS, backup codes, or ID, and monitor progress with realistic wait times.',
      icon: Icons.checklist_rounded,
      secondaryIcon: Icons.schedule_rounded,
      highlights: <String>[
        'Key step priority markers',
        'Live progress percentage bars',
        'Estimated review windows',
      ],
      accentColor: Color(0xFF38BDF8),
    ),
    _OnboardingSlideData(
      badge: 'APPEAL & NOTES',
      title: 'Ready-to-Send Appeal Drafts',
      description:
          'Generate clear, editable support appeals tailored to your case. Copy them in one tap and log ticket IDs in your timeline.',
      icon: Icons.mark_email_read_rounded,
      secondaryIcon: Icons.history_edu_rounded,
      highlights: <String>[
        'Auto-tailored appeal messages',
        'One-tap clipboard copy',
        'Timestamped case notes',
      ],
      accentColor: AppTheme.royalBlue,
    ),
    _OnboardingSlideData(
      badge: 'PRIVACY FIRST',
      title: '100% Offline & Scam-Safe',
      description:
          'Your data stays strictly on your device—no login, no passwords, no OTPs stored. Verify official domains before you submit.',
      icon: Icons.lock_rounded,
      secondaryIcon: Icons.verified_user_rounded,
      highlights: <String>[
        'Zero passwords or OTP storage',
        'Official domain anti-phishing',
        'Anti-scam red flag warnings',
      ],
      accentColor: Color(0xFF60A5FA),
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_isLastPage) {
      widget.onCompleted();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _goBack() {
    if (_currentPage == 0) {
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.obsidian,
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.45),
                radius: 1.05,
                colors: [
                  AppTheme.royalBlue.withValues(alpha: 0.28),
                  const Color(0xFF0E1B38).withValues(alpha: 0.45),
                  AppTheme.obsidian,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top brand header + Skip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 6),
                  child: Row(
                    children: [
                      const RegainIdLogo(size: 34, showGlow: false),
                      const SizedBox(width: 10),
                      const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Regain',
                              style: TextStyle(
                                color: AppTheme.pureWhite,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                              ),
                            ),
                            TextSpan(
                              text: 'ID',
                              style: TextStyle(
                                color: AppTheme.electricBlue,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (!_isLastPage)
                        TextButton(
                          onPressed: widget.onCompleted,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFCBD5E1),
                          ),
                          child: const Text(
                            'Skip',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ),
                // Swipeable feature slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      return _OnboardingSlideView(data: _slides[index]);
                    },
                  ),
                ),
                // Indicators + Navigation controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(_slides.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.electricBlue
                                  : AppTheme.pureWhite.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          if (_currentPage > 0) ...[
                            IconButton.outlined(
                              onPressed: _goBack,
                              tooltip: 'Previous slide',
                              style: IconButton.styleFrom(
                                foregroundColor: AppTheme.pureWhite,
                                side: BorderSide(
                                  color:
                                      AppTheme.pureWhite.withValues(alpha: 0.22),
                                ),
                                minimumSize: const Size(52, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: FilledButton.icon(
                                onPressed: _goNext,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _isLastPage
                                      ? AppTheme.pureWhite
                                      : AppTheme.electricBlue,
                                  foregroundColor: _isLastPage
                                      ? AppTheme.obsidian
                                      : AppTheme.pureWhite,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                iconAlignment: IconAlignment.end,
                                icon: Icon(
                                  _isLastPage
                                      ? Icons.verified_user_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  _isLastPage ? 'Get Started' : 'Continue',
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${AppConstants.appName} keeps all checklists strictly on this device.',
                        style: TextStyle(
                          color: AppTheme.pureWhite.withValues(alpha: 0.45),
                          fontSize: 11.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Visual showcase card
          Container(
            width: 184,
            height: 184,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.charcoal,
                  data.accentColor.withValues(alpha: 0.24),
                ],
              ),
              borderRadius: BorderRadius.circular(42),
              border: Border.all(
                color: data.accentColor.withValues(alpha: 0.42),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: data.accentColor.withValues(alpha: 0.22),
                  blurRadius: 34,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 118,
                  height: 118,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.pureWhite.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.deepBlue, data.accentColor],
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Icon(
                    data.icon,
                    color: AppTheme.pureWhite,
                    size: 42,
                  ),
                ),
                Positioned(
                  right: 20,
                  bottom: 20,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.obsidian,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: AppTheme.electricBlue.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Icon(
                      data.secondaryIcon,
                      color: const Color(0xFF93C5FD),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: data.accentColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: data.accentColor.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              data.badge,
              style: const TextStyle(
                color: Color(0xFFBFDBFE),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 27,
              height: 1.18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 14.5,
              height: 1.48,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.charcoal.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.slateBorderDark,
              ),
            ),
            child: Column(
              children: data.highlights
                  .map(
                    (point) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: data.accentColor.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Color(0xFF93C5FD),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              point,
                              style: const TextStyle(
                                color: AppTheme.pureWhite,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
