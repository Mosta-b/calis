import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/settings/domain/entities/settings.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';

/// Raw data collected for the Today dashboard before it is shaped into a
/// [HomeOverview].
class HomeModel {
  const HomeModel({
    required this.readyWorkouts,
    required this.allWorkouts,
    required this.sessions,
    required this.settings,
  });

  final List<Workout> readyWorkouts;
  final List<Workout> allWorkouts;
  final List<WorkoutSession> sessions;
  final AppSettings settings;
}
