import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

typedef GetWorkoutsUseCase = Future<List<Workout>> Function();

/// Reads ready and custom workouts, newest first.
Future<List<Workout>> getWorkouts(WorkoutRepository repository) async {
  final ready = repository.getReadyWorkouts();
  final custom = await repository.getCustomWorkouts();
  return [...ready, ...custom];
}
