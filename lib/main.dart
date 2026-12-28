import 'package:calis/core/config/app.dart';
import 'package:calis/core/config/app_dependencies.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/app_storage_service.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final documents = await getApplicationDocumentsDirectory();
  final storage = AppStorageService(
    p.join(documents.path, AppConstants.dataFolderName),
  );
  final dependencies = await AppDependencies.create(storage: storage);

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bg,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: AppColors.bg,
    ),
  );

  runApp(CalisApp(dependencies: dependencies));
}
