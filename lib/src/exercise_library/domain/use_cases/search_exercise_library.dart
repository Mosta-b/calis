import '../entities/exercise_library.dart';
import '../repositories/exercise_library_repository.dart';

typedef SearchExerciseLibraryUseCase = List<ExerciseGuide> Function(
    String query, String filterId);

/// Finds exercises, optionally filtered and searched.
List<ExerciseGuide> searchLibrary(
  ExerciseLibraryRepository repository, {
  String query = '',
  String filterId = 'all',
}) {
  return repository.search(query: query, filterId: filterId);
}
