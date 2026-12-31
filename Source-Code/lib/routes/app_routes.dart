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

abstract final class AppRoutes {
  static Future<void> openCaseDetail(
    BuildContext context, {
    required RegainIdController controller,
    required String caseId,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CaseDetailScreen(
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
      MaterialPageRoute<void>(
        builder: (_) => ProblemInstructionsScreen(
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
      MaterialPageRoute<void>(
        builder: (_) => OfficialLinksScreen(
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
      MaterialPageRoute<void>(
        builder: (_) => SecurityTipsScreen(controller: controller),
      ),
    );
  }

  static Future<void> openRecoveryHistory(
    BuildContext context, {
    required RegainIdController controller,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecoveryHistoryScreen(controller: controller),
      ),
    );
  }

  static Future<void> openNotifications(
    BuildContext context, {
    required RegainIdController controller,
    required VoidCallback onResumeWizard,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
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
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          controller: controller,
          onResumeWizard: onResumeWizard,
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
      MaterialPageRoute<void>(
        builder: (_) => HelpSupportScreen(
          controller: controller,
          onStartPlatformRecovery: onStartPlatformRecovery,
        ),
      ),
    );
  }
}
