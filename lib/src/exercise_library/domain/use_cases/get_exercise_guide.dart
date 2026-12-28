import 'package:calis/src/workouts/domain/entities/workout.dart';

import '../entities/exercise_library.dart';
import '../repositories/exercise_library_repository.dart';

typedef GetExerciseGuideUseCase = ExerciseGuide? Function(
    Exercise exercise, Workout? workout, String? id);

/// Returns the guide for a bodyweight exercise, or null if none found.
/// Used by the workout editor and the workout detail screen.
ExerciseGuide? getGuide(
  ExerciseLibraryRepository repository,
  Exercise exercise,
  Workout? workout,
  String? id,
) {
  if (workout != null) {
    return repository.guideForWorkout(workout);
  }
  if (id != null) {
    return repository.byId(id);
  }
  return repository.guideFor(exercise);
}
