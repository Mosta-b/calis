import 'package:calis/src/workouts/domain/entities/workout.dart';

import '../entities/custom_exercise_guide.dart';
import '../entities/exercise_library.dart';

abstract class ExerciseLibraryRepository {
  ExerciseLibraryCatalog getCatalog();

  /// Loads user-created moves from storage into the catalog.
  Future<void> loadCustomGuides();

  Future<void> addCustomGuide(CustomExerciseGuide guide);

  Future<void> deleteCustomGuide(String guideId);

  ExerciseGuide? byId(String id);

  ExerciseGuide? byName(String name);

  /// Find the library entry for an exercise. Old saved workouts have no
  /// library id, so their name is checked as a fallback.
  ExerciseGuide? guideFor(Exercise exercise);

  ExerciseGuide? guideForWorkout(Workout workout);

  List<ExerciseGuide> search({String query = '', String filterId = 'all'});
}
