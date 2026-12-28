import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/root_shell.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

class CalisApp extends StatelessWidget {
  const CalisApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: MaterialApp(
        title: 'Calis',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const RootShell(),
      ),
    );
  }
}
