import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/regain_id_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = RegainIdController();
  await controller.initialize();
  runApp(RegainIdApp(controller: controller));
}
