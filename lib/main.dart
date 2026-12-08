import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app/game_controller.dart';
import 'core/save/file_save_store.dart';
import 'core/save/save_service.dart';
import 'ui/screens/menu_screen.dart';
import 'ui/theme.dart';
import 'ui/widgets/game_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final controller = GameController(SaveService(FileSaveStore()));
  runApp(PolisimApp(controller: controller));
}

class PolisimApp extends StatelessWidget {
  final GameController controller;

  const PolisimApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return GameScope(
      notifier: controller,
      child: MaterialApp(
        title: 'Polisim',
        debugShowCheckedModeBanner: false,
        theme: polisimTheme,
        home: const MenuScreen(),
      ),
    );
  }
}
