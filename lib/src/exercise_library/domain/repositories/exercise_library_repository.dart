import 'package:calis/src/workouts/domain/entities/workout.dart';

import '../entities/exercise_library.dart';

abstract class ExerciseLibraryRepository {
  ExerciseLibraryCatalog getCatalog();

  ExerciseGuide? byId(String id);

  ExerciseGuide? byName(String name);

  /// Find the library entry for an exercise. Old saved workouts have no
  /// library id, so their name is checked as a fallback.
  ExerciseGuide? guideFor(Exercise exercise);

  ExerciseGuide? guideForWorkout(Workout workout);

  List<ExerciseGuide> search({String query = '', String filterId = 'all'});
}
