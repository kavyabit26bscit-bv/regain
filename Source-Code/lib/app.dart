import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/regain_id_controller.dart';
import 'screens/auth/login_screen.dart';
import 'screens/cases_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/recovery_wizard_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class RegainIdApp extends StatefulWidget {
  const RegainIdApp({
    super.key,
    this.controller,
    this.showSplash = true,
    this.showOnboarding,
    this.showAuth,
  });

  final RegainIdController? controller;
  final bool showSplash;
  final bool? showOnboarding;
  final bool? showAuth;

  @override
  State<RegainIdApp> createState() => _RegainIdAppState();
}

class _RegainIdAppState extends State<RegainIdApp> {
  late final RegainIdController _controller;
  late final bool _ownsController;
  late bool _showingSplash;
  int _selectedIndex = 0;
  String? _preselectedCategoryId;
  String? _preselectedPlatformId;
  String? _preselectedReasonId;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? RegainIdController();
    _showingSplash = widget.showSplash;
    if (!_controller.isLoaded) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openRecoveryWizard({
    String? categoryId,
    String? platformId,
    String? reasonId,
  }) {
    setState(() {
      _preselectedCategoryId = categoryId;
      _preselectedPlatformId = platformId;
      _preselectedReasonId = reasonId;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final pages = <Widget>[
          DashboardScreen(
            controller: _controller,
            onStartRecovery: () => _openRecoveryWizard(),
            onPlatformTap: (platform) =>
                _openRecoveryWizard(platformId: platform.id),
            onProblemTap: (reason) =>
                _openRecoveryWizard(reasonId: reason.name),
            onCategoryTap: (category) =>
                _openRecoveryWizard(categoryId: category.name),
            onOpenCases: () => setState(() => _selectedIndex = 2),
          ),
          RecoveryWizardScreen(
            controller: _controller,
            initialCategoryId: _preselectedCategoryId,
            initialPlatformId: _preselectedPlatformId,
            initialReasonId: _preselectedReasonId,
            onCaseCreated: () => setState(() {
              _preselectedCategoryId = null;
              _preselectedPlatformId = null;
              _preselectedReasonId = null;
              _selectedIndex = 2;
            }),
          ),
          CasesScreen(
            controller: _controller,
            onStartRecovery: () => _openRecoveryWizard(),
          ),
          GuideScreen(
            controller: _controller,
            onStartPlatformRecovery: (platform) =>
                _openRecoveryWizard(platformId: platform.id),
            onResumeWizard: () => _openRecoveryWizard(),
          ),
        ];

        final shouldShowOnboarding =
            widget.showOnboarding ?? !_controller.hasCompletedOnboarding;
        final shouldShowAuth = widget.showAuth ?? !_controller.isAuthenticated;

        final Widget activeHome;
        if (_showingSplash) {
          activeHome = SplashScreen(
            key: const ValueKey<String>('splash'),
            onFinished: () {
              if (mounted) {
                setState(() => _showingSplash = false);
              }
            },
          );
        } else if (shouldShowOnboarding) {
          activeHome = OnboardingScreen(
            key: const ValueKey<String>('onboarding'),
            onCompleted: () {
              _controller.completeOnboarding();
            },
          );
        } else if (shouldShowAuth) {
          activeHome = LoginScreen(
            key: const ValueKey<String>('login'),
            controller: _controller,
          );
        } else {
          activeHome = Scaffold(
            key: const ValueKey<String>('shell'),
            body: TweenAnimationBuilder<double>(
              key: ValueKey<int>(_selectedIndex),
              tween: Tween<double>(begin: 0.92, end: 1.0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, (1.0 - value) * 90),
                    child: child,
                  ),
                );
              },
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_moderator_outlined),
                  selectedIcon: Icon(Icons.add_moderator_rounded),
                  label: 'Recover',
                ),
                NavigationDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder_rounded),
                  label: 'Cases',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Guide',
                ),
              ],
            ),
          );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 280),
          themeAnimationCurve: Curves.easeInOut,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: slide, child: child),
              );
            },
            child: activeHome,
          ),
        );
      },
    );
  }
}
