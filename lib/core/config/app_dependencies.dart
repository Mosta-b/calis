import 'dart:async';

import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/body_tracker/body_tracker_initializer.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_bloc.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_event.dart';
import 'package:calis/src/exercise_library/exercise_library_initializer.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_event.dart';
import 'package:calis/src/home/home_initializer.dart';
import 'package:calis/src/home/presentation/bloc/home_bloc.dart';
import 'package:calis/src/home/presentation/bloc/home_event.dart';
import 'package:calis/src/progress/progress_initializer.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/progress/presentation/bloc/progress_event.dart';
import 'package:calis/src/settings/settings_initializer.dart';
import 'package:calis/src/settings/presentation/bloc/settings_bloc.dart';
import 'package:calis/src/settings/presentation/bloc/settings_event.dart';
import 'package:calis/src/timer/timer_initializer.dart';
import 'package:calis/src/timer/presentation/bloc/timer_bloc.dart';
import 'package:calis/src/timer/presentation/bloc/timer_event.dart';
import 'package:calis/src/workouts/workouts_initializer.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_bloc.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_event.dart';

/// Owns the core storage and the feature blocs for one app session.
class AppDependencies {
  AppDependencies._({
    required this.storage,
    required this.homeBloc,
    required this.workoutsBloc,
    required this.exerciseLibraryBloc,
    required this.progressBloc,
    required this.bodyTrackerBloc,
    required this.timerBloc,
    required this.settingsBloc,
    required this._subscriptions,
  });

  final StorageService storage;
  final HomeBloc homeBloc;
  final WorkoutsBloc workoutsBloc;
  final ExerciseLibraryBloc exerciseLibraryBloc;
  final ProgressBloc progressBloc;
  final BodyTrackerBloc bodyTrackerBloc;
  final TimerBloc timerBloc;
  final SettingsBloc settingsBloc;
  final List<StreamSubscription<Set<String>>> _subscriptions;

  /// Loads initial data for every feature and wires cross-feature refreshes.
  static Future<AppDependencies> create({required StorageService storage}) async {
    await storage.init();

    final settingsInitializer = SettingsInitializer(storage: storage);
    final settingsBloc = await settingsInitializer.createBloc();

    final workoutsInitializer = WorkoutsInitializer(storage: storage);
    final workoutsBloc = await workoutsInitializer.createBloc();

    final libraryInitializer = ExerciseLibraryInitializer(storage: storage);
    final exerciseLibraryBloc = libraryInitializer.createBloc();

    final progressInitializer = ProgressInitializer(storage: storage);
    final progressBloc = await progressInitializer.createBloc();

    final bodyInitializer = BodyTrackerInitializer(storage: storage);
    final bodyTrackerBloc = await bodyInitializer.createBloc();

    final timerInitializer = TimerInitializer(
      settingsRepository: settingsInitializer.repository,
    );
    final timerBloc = await timerInitializer.createBloc();

    final homeInitializer = HomeInitializer(
      workouts: workoutsInitializer.repository,
      progress: progressInitializer.repository,
      settings: settingsInitializer.repository,
    );
    final homeBloc = await homeInitializer.createBloc();

    final subscriptions = <StreamSubscription<Set<String>>>[
      storage.changes.listen((keys) {
        if (keys.contains(AppConstants.keyCustomWorkouts)) {
          workoutsBloc.add(const WorkoutsRequested());
          homeBloc.add(const HomeRequested());
        }
        if (keys.contains(AppConstants.keySessions)) {
          progressBloc.add(const ProgressRequested());
          homeBloc.add(const HomeRequested());
        }
        if (keys.contains(AppConstants.keyBodyMetrics)) {
          bodyTrackerBloc.add(const BodyTrackerRequested());
        }
        if (keys.contains(AppConstants.keySettings)) {
          settingsBloc.add(const SettingsRequested());
          timerBloc.add(const TimerRequested());
          homeBloc.add(const HomeRequested());
        }
      }),
    ];

    settingsBloc.add(const SettingsRequested());
    workoutsBloc.add(const WorkoutsRequested());
    exerciseLibraryBloc.add(const ExerciseLibraryRequested());
    progressBloc.add(const ProgressRequested());
    bodyTrackerBloc.add(const BodyTrackerRequested());
    timerBloc.add(const TimerRequested());
    homeBloc.add(const HomeRequested());

    return AppDependencies._(
      storage: storage,
      homeBloc: homeBloc,
      workoutsBloc: workoutsBloc,
      exerciseLibraryBloc: exerciseLibraryBloc,
      progressBloc: progressBloc,
      bodyTrackerBloc: bodyTrackerBloc,
      timerBloc: timerBloc,
      settingsBloc: settingsBloc,
      subscriptions: subscriptions,
    );
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await homeBloc.close();
    await workoutsBloc.close();
    await exerciseLibraryBloc.close();
    await progressBloc.close();
    await bodyTrackerBloc.close();
    await timerBloc.close();
    await settingsBloc.close();
    await storage.dispose();
  }
}
