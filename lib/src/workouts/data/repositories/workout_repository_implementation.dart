import '../../domain/entities/workout.dart';
import '../../domain/repositories/workout_repository.dart';
import '../data_source/workouts_data_source.dart';

class WorkoutRepositoryImplementation implements WorkoutRepository {
  const WorkoutRepositoryImplementation(this._dataSource);

  final WorkoutsDataSource _dataSource;

  @override
  Future<List<Workout>> getWorkouts() async {
    final custom = await _dataSource.fetchCustomWorkouts();
    return [..._dataSource.getReadyWorkouts(), ...custom];
  }

  @override
  Future<List<Workout>> getCustomWorkouts() =>
      _dataSource.fetchCustomWorkouts();

  @override
  List<Workout> getReadyWorkouts() => _dataSource.getReadyWorkouts();

  @override
  Future<void> saveCustomWorkout(Workout workout) async {
    final custom = await _dataSource.fetchCustomWorkouts();
    final index = custom.indexWhere((item) => item.id == workout.id);
    if (index == -1) {
      custom.insert(0, workout);
    } else {
      custom[index] = workout;
    }
    await _dataSource.saveCustomWorkouts(custom);
  }

  @override
  Future<void> deleteCustomWorkout(String workoutId) async {
    final custom = await _dataSource.fetchCustomWorkouts();
    final index = custom.indexWhere((item) => item.id == workoutId);
    if (index == -1) return;
    final removed = custom.removeAt(index);
    await _dataSource.saveCustomWorkouts(custom);
    await cleanupMediaIfUnused(removed.coverFile);
    await cleanupMediaIfUnused(removed.videoFile);
  }

  @override
  Future<String> importMedia(String sourcePath, {required bool isVideo}) =>
      _dataSource.importMedia(sourcePath, isVideo: isVideo);

  @override
  Future<void> cleanupMediaIfUnused(String? relativePath) async {
    if (relativePath == null) return;
    final custom = await _dataSource.fetchCustomWorkouts();
    final stillUsed = custom.any(
      (workout) =>
          workout.coverFile == relativePath ||
          workout.videoFile == relativePath,
    );
    if (!stillUsed) await _dataSource.deleteMedia(relativePath);
  }
}
