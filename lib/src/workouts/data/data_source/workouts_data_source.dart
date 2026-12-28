import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/storage_service.dart';

import '../../domain/entities/workout.dart';
import '../model/workout_model.dart';
import 'ready_workouts_data.dart';

class WorkoutsDataSource {
  WorkoutsDataSource(this._storage, {List<Workout>? readyWorkouts})
    : _readyWorkouts = readyWorkouts ?? kReadyWorkouts;

  final StorageService _storage;
  final List<Workout> _readyWorkouts;

  List<Workout> getReadyWorkouts() => List.unmodifiable(_readyWorkouts);

  Future<List<Workout>> fetchCustomWorkouts() async {
    final raw = await _storage.read(AppConstants.keyCustomWorkouts);
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map(
          (item) => WorkoutModel.fromJson(
            Map<String, dynamic>.from(item),
          ).toEntity(),
        )
        .toList();
  }

  Future<void> saveCustomWorkouts(List<Workout> workouts) {
    return _storage.write(
      AppConstants.keyCustomWorkouts,
      workouts.map((item) => WorkoutModel.fromEntity(item).toJson()).toList(),
    );
  }

  Future<String> importMedia(String sourcePath, {required bool isVideo}) =>
      _storage.importMedia(sourcePath, isVideo: isVideo);

  Future<void> deleteMedia(String relativePath) =>
      _storage.deleteMedia(relativePath);
}
