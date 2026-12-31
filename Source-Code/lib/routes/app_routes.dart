import 'package:material_ui/material_ui.dart';

import '../models/lock_reason.dart';
import '../providers/regain_id_controller.dart';
import '../screens/case_detail_screen.dart';
import '../screens/problem_instructions_screen.dart';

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
}
