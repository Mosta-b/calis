import '../repositories/workout_repository.dart';

typedef DeleteWorkoutUseCase = Future<void> Function(String workoutId);

/// Removes a custom workout id and refreshes the list.
Future<void> deleteWorkout(
  WorkoutRepository repository,
  String workoutId,
) async {
  return repository.deleteCustomWorkout(workoutId);
}
