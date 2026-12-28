import '../entities/exercise_library.dart';
import '../repositories/exercise_library_repository.dart';

typedef GetExerciseLibraryUseCase = ExerciseLibraryCatalog Function();

/// Returns the full catalog (guides plus filter chips).
ExerciseLibraryCatalog getCatalog(ExerciseLibraryRepository repository) {
  return repository.getCatalog();
}
