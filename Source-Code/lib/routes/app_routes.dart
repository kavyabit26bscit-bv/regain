import 'package:material_ui/material_ui.dart';

import '../providers/regain_id_controller.dart';
import '../screens/case_detail_screen.dart';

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
}
