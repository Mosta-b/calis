import '../entities/workout.dart';

abstract class WorkoutRepository {
  /// Ready plans first, then personal plans (newest first).
  Future<List<Workout>> getWorkouts();

  Future<List<Workout>> getCustomWorkouts();

  List<Workout> getReadyWorkouts();

  Future<void> saveCustomWorkout(Workout workout);

  Future<void> deleteCustomWorkout(String workoutId);

  Future<String> importMedia(String sourcePath, {required bool isVideo});

  Future<void> cleanupMediaIfUnused(String? relativePath);
}
