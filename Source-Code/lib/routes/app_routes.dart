import 'package:material_ui/material_ui.dart';

import '../models/lock_reason.dart';
import '../models/platform_template.dart';
import '../providers/regain_id_controller.dart';
import '../screens/case_detail_screen.dart';
import '../screens/help_support_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/official_links_screen.dart';
import '../screens/problem_instructions_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/recovery_history_screen.dart';
import '../screens/security_tips_screen.dart';
import '../screens/settings_screen.dart';

abstract final class AppRoutes {
  static Route<T> _smoothRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final slide = Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(curved);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }

  static Future<void> openCaseDetail(
    BuildContext context, {
    required RegainIdController controller,
    required String caseId,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        CaseDetailScreen(
          controller: controller,
          caseId: caseId,
        ),
      ),
    );
  }

  static Future<void> openProblemInstructions(
    BuildContext context, {
    required LockReason reason,
    required ValueChanged<LockReason> onStartRecovery,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        ProblemInstructionsScreen(
          initialReason: reason,
          onStartRecovery: onStartRecovery,
        ),
      ),
    );
  }

  static Future<void> openOfficialLinks(
    BuildContext context, {
    required ValueChanged<PlatformTemplate> onStartRecovery,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        OfficialLinksScreen(
          onStartRecovery: onStartRecovery,
        ),
      ),
    );
  }

  static Future<void> openSecurityTips(
    BuildContext context, {
    required RegainIdController controller,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(SecurityTipsScreen(controller: controller)),
    );
  }

  static Future<void> openRecoveryHistory(
    BuildContext context, {
    required RegainIdController controller,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(RecoveryHistoryScreen(controller: controller)),
    );
  }

  static Future<void> openNotifications(
    BuildContext context, {
    required RegainIdController controller,
    required VoidCallback onResumeWizard,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        NotificationsScreen(
          controller: controller,
          onResumeWizard: onResumeWizard,
        ),
      ),
    );
  }

  static Future<void> openProfile(
    BuildContext context, {
    required RegainIdController controller,
    required VoidCallback onResumeWizard,
    ValueChanged<PlatformTemplate>? onStartPlatformRecovery,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        ProfileScreen(
          controller: controller,
          onResumeWizard: onResumeWizard,
          onStartPlatformRecovery: onStartPlatformRecovery,
        ),
      ),
    );
  }

  static Future<void> openHelpSupport(
    BuildContext context, {
    required RegainIdController controller,
    required ValueChanged<PlatformTemplate> onStartPlatformRecovery,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        HelpSupportScreen(
          controller: controller,
          onStartPlatformRecovery: onStartPlatformRecovery,
        ),
      ),
    );
  }

  static Future<void> openSettings(
    BuildContext context, {
    required RegainIdController controller,
    required VoidCallback onResumeWizard,
    required ValueChanged<PlatformTemplate> onStartPlatformRecovery,
  }) {
    return Navigator.of(context).push(
      _smoothRoute<void>(
        SettingsScreen(
          controller: controller,
          onResumeWizard: onResumeWizard,
          onStartPlatformRecovery: onStartPlatformRecovery,
        ),
      ),
    );
  }
}
