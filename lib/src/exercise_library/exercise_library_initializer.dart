import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';

import 'data/repositories/exercise_library_repository_implementation.dart';
import 'domain/repositories/exercise_library_repository.dart';
import 'domain/use_cases/get_exercise_guide.dart' as guide_uc;
import 'domain/use_cases/get_exercise_library.dart' as library_uc;
import 'domain/use_cases/search_exercise_library.dart' as search_uc;
import 'presentation/bloc/exercise_library_bloc.dart';

class ExerciseLibraryInitializer {
  ExerciseLibraryInitializer({StorageService? storage}) {
    repository = ExerciseLibraryRepositoryImplementation(storage: storage);
    getLibrary = () => library_uc.getCatalog(repository);
    searchLibrary = (query, filterId) =>
        search_uc.searchLibrary(repository, query: query, filterId: filterId);
    getGuide = (Exercise exercise, Workout? workout, String? id) =>
        guide_uc.getGuide(repository, exercise, workout, id);
  }

  late final ExerciseLibraryRepository repository;
  late final library_uc.GetExerciseLibraryUseCase getLibrary;
  late final search_uc.SearchExerciseLibraryUseCase searchLibrary;
  late final guide_uc.GetExerciseGuideUseCase getGuide;

  ExerciseLibraryBloc createBloc() {
    return ExerciseLibraryBloc(
      searchLibrary: searchLibrary,
      getGuide: getGuide,
      loadCustomGuides: () => repository.loadCustomGuides(),
      addCustomGuide: (guide) => repository.addCustomGuide(guide),
      deleteCustomGuide: (id) => repository.deleteCustomGuide(id),
    );
  }
}
