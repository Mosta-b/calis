import 'package:calis/core/config/app_dependencies.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_bloc.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/home/presentation/bloc/home_bloc.dart';
import 'package:calis/src/home/presentation/widgets/pages/root_shell.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/settings/presentation/bloc/settings_bloc.dart';
import 'package:calis/src/timer/presentation/bloc/timer_bloc.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CalisApp extends StatelessWidget {
  const CalisApp({super.key, required this.dependencies, this.home});

  final AppDependencies dependencies;

  /// Tests can open a single page directly. Normal runs start at [RootShell].
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: dependencies.storage),
        BlocProvider<SettingsBloc>.value(value: dependencies.settingsBloc),
        BlocProvider<WorkoutsBloc>.value(value: dependencies.workoutsBloc),
        BlocProvider<ExerciseLibraryBloc>.value(
          value: dependencies.exerciseLibraryBloc,
        ),
        BlocProvider<ProgressBloc>.value(value: dependencies.progressBloc),
        BlocProvider<BodyTrackerBloc>.value(value: dependencies.bodyTrackerBloc),
        BlocProvider<TimerBloc>.value(value: dependencies.timerBloc),
        BlocProvider<HomeBloc>.value(value: dependencies.homeBloc),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: home ?? const RootShell(),
      ),
    );
  }
}
