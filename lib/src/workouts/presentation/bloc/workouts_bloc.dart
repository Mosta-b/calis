import 'package:calis/core/constant/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/domain/use_cases/cleanup_workout_media.dart' as cleanup_uc;
import 'package:calis/src/workouts/domain/use_cases/delete_workout.dart' as delete_uc;
import 'package:calis/src/workouts/domain/use_cases/import_workout_media.dart' as import_uc;
import 'package:calis/src/workouts/domain/use_cases/save_workout.dart' as save_uc;
import 'package:calis/src/workouts/domain/use_cases/get_workouts.dart' as get_uc;
import 'workouts_event.dart';
import 'workouts_state.dart';

/// Holds workouts state, handles add/edit/delete, and the actions that change it.
class WorkoutsBloc extends Bloc<WorkoutsEvent, WorkoutsState> {
  final get_uc.GetWorkoutsUseCase getWorkouts;
  final save_uc.SaveWorkoutUseCase saveWorkout;
  final delete_uc.DeleteWorkoutUseCase deleteWorkout;
  final import_uc.ImportMediaUseCase _importMedia;
  final cleanup_uc.CleanupMediaUseCase cleanupMedia;

  WorkoutsBloc({
    required this.getWorkouts,
    required this.saveWorkout,
    required this.deleteWorkout,
    required this._importMedia,
    required this.cleanupMedia,
  }) : super(const WorkoutsState(status: LoadStatus.loading)) {
    on<WorkoutsRequested>((event, emit) async {
      try {
        emit(state.copyWith(status: LoadStatus.loading));
        final workouts = await getWorkouts();
        emit(WorkoutsState(status: LoadStatus.loaded, workouts: workouts));
      } catch (error) {
        if (error is Exception) {
          emit(state.copyWith(status: LoadStatus.failure));
        } else {
          rethrow;
        }
      }
    });
  }

  /// Returns a workout by its stable id, or null when not found.
  Workout? byId(String id) =>
      state.workouts.where((workout) => workout.id == id).firstOrNull;

  /// Imports media for a workout and returns the relative path on success.
  Future<String?> importMedia(String pickedPath, {bool isVideo = false}) async {
    try {
      return await _importMedia(pickedPath, isVideo: isVideo);
    } catch (_) {
      return null;
    }
  }

  /// Saves a custom workout and refreshes the list.
  Future<void> saveCustom(Workout workout) async {
    try {
      await saveWorkout(workout);
      add(const WorkoutsRequested());
    } catch (_) {
      return;
    }
  }

  /// Deletes a custom workout and refreshes the list.
  Future<void> deleteCustom(String workoutId) async {
    try {
      await deleteWorkout(workoutId);
      add(const WorkoutsRequested());
    } catch (_) {
      return;
    }
  }

  /// Cleans up the private media for a workout once the user deletes or edits it.
  Future<void> cleanupMediaIfUnused(String relativePath) async {
    try {
      await cleanupMedia(relativePath);
    } catch (_) {
      return;
    }
  }
}
