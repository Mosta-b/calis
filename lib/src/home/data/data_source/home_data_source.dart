import 'package:calis/src/progress/domain/repositories/progress_repository.dart';
import 'package:calis/src/settings/domain/repositories/settings_repository.dart';
import 'package:calis/src/workouts/domain/repositories/workout_repository.dart';

import '../model/home_model.dart';

/// Composes the data shown on Today from the workouts, progress and settings
/// features. Today does not keep data of its own.
class HomeDataSource {
  const HomeDataSource({
    required WorkoutRepository workouts,
    required ProgressRepository progress,
    required SettingsRepository settings,
  }) : _workouts = workouts,
       _progress = progress,
       _settings = settings;

  final WorkoutRepository _workouts;
  final ProgressRepository _progress;
  final SettingsRepository _settings;

  Future<HomeModel> fetchOverview() async {
    return HomeModel(
      readyWorkouts: _workouts.getReadyWorkouts(),
      allWorkouts: await _workouts.getWorkouts(),
      sessions: await _progress.getSessions(),
      settings: await _settings.getSettings(),
    );
  }
}
