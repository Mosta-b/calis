import 'package:calis/core/services/storage_service.dart';

import 'data/data_source/workouts_data_source.dart';
import 'data/repositories/workout_repository_implementation.dart';
import 'domain/entities/workout.dart';
import 'domain/repositories/workout_repository.dart';
import 'domain/use_cases/cleanup_workout_media.dart' as cleanup_uc;
import 'domain/use_cases/delete_workout.dart' as delete_uc;
import 'domain/use_cases/get_workouts.dart' as get_uc;
import 'domain/use_cases/import_workout_media.dart' as import_uc;
import 'domain/use_cases/save_workout.dart' as save_uc;
import 'presentation/bloc/workouts_bloc.dart';

/// Builds the workouts data layer, use cases and bloc.
class WorkoutsInitializer {
  WorkoutsInitializer({
    required StorageService storage,
    List<Workout>? readyWorkouts,
  }) {
    final dataSource = WorkoutsDataSource(
      storage,
      readyWorkouts: readyWorkouts,
    );
    repository = WorkoutRepositoryImplementation(dataSource);
    getWorkouts = () => get_uc.getWorkouts(repository);
    saveWorkout = (workout) => save_uc.saveWorkout(repository, workout);
    deleteWorkout = (id) => delete_uc.deleteWorkout(repository, id);
    importMedia = (path, {required isVideo}) =>
        import_uc.importMedia(repository, path, isVideo: isVideo);
    cleanupMedia = (path) => cleanup_uc.cleanupMedia(repository, path);
  }

  late final WorkoutRepository repository;
  late final get_uc.GetWorkoutsUseCase getWorkouts;
  late final save_uc.SaveWorkoutUseCase saveWorkout;
  late final delete_uc.DeleteWorkoutUseCase deleteWorkout;
  late final import_uc.ImportMediaUseCase importMedia;
  late final cleanup_uc.CleanupMediaUseCase cleanupMedia;

  Future<WorkoutsBloc> createBloc() async {
    return WorkoutsBloc(
      getWorkouts: getWorkouts,
      saveWorkout: saveWorkout,
      deleteWorkout: deleteWorkout,
      importMedia: importMedia,
      cleanupMedia: cleanupMedia,
    );
  }
}
