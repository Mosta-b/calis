import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

typedef SaveWorkoutUseCase = Future<void> Function(Workout workout);

/// Saves a custom workout once the user creates or edits it.
Future<void> saveWorkout(
  WorkoutRepository repository,
  Workout workout,
) async {
  return repository.saveCustomWorkout(workout);
}
