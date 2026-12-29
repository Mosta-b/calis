import 'package:calis/core/constant/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/exercise_library/domain/entities/custom_exercise_guide.dart';
import 'package:calis/src/exercise_library/domain/use_cases/get_exercise_guide.dart';
import 'package:calis/src/exercise_library/domain/use_cases/search_exercise_library.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'exercise_library_event.dart';
import 'exercise_library_state.dart';

/// Handles search, filtering, and guide lookups for the exercise library.
class ExerciseLibraryBloc
    extends Bloc<ExerciseLibraryEvent, ExerciseLibraryState> {
  final SearchExerciseLibraryUseCase searchLibrary;
  final GetExerciseGuideUseCase getGuide;
  final Future<void> Function() loadCustomGuides;
  final Future<void> Function(CustomExerciseGuide) addCustomGuide;
  final Future<void> Function(String) deleteCustomGuide;

  ExerciseLibraryBloc({
    required this.searchLibrary,
    required this.getGuide,
    required this.loadCustomGuides,
    required this.addCustomGuide,
    required this.deleteCustomGuide,
  }) : super(const ExerciseLibraryState(status: LoadStatus.loading)) {
    on((event, emit) async {
      if (event is ExerciseLibraryRequested) {
        emit(state.copyWith(status: LoadStatus.loading));
        try {
          await loadCustomGuides();
          final guides = searchLibrary('', 'all');
          emit(
            ExerciseLibraryState(
              status: LoadStatus.loaded,
              guides: guides,
              results: guides,
              query: '',
              filterId: 'all',
              filters: kMuscleFilters,
            ),
          );
        } catch (error) {
          if (error is Exception) {
            emit(state.copyWith(status: LoadStatus.failure));
          } else {
            rethrow;
          }
        }
      }

      if (event is ExerciseLibraryQueryChanged) {
        try {
          final results = searchLibrary(event.query, state.filterId);
          emit(state.copyWith(
              status: LoadStatus.loaded,
              query: event.query,
              guides: results,
              results: results));
        } catch (_) {
          return;
        }
      }

      if (event is ExerciseLibraryFilterChanged) {
        try {
          final results = searchLibrary(state.query, event.filterId);
          emit(state.copyWith(
              status: LoadStatus.loaded,
              filterId: event.filterId,
              guides: results,
              results: results));
        } catch (_) {
          return;
        }
      }

      if (event is ExerciseLibraryCustomGuideAdded) {
        try {
          await addCustomGuide(event.guide);
          final refreshed = searchLibrary(state.query, state.filterId);
          emit(state.copyWith(
              status: LoadStatus.loaded,
              guides: refreshed,
              results: refreshed));
        } catch (_) {
          return;
        }
      }

      if (event is ExerciseLibraryCustomGuideRemoved) {
        try {
          await deleteCustomGuide(event.guideId);
          final refreshed = searchLibrary(state.query, state.filterId);
          emit(state.copyWith(
              status: LoadStatus.loaded,
              guides: refreshed,
              results: refreshed));
        } catch (_) {
          return;
        }
      }
    });
  }

  /// Returns the guide for a bodyweight exercise, or null if none found.
  /// Used by the workout editor and the workout detail screen.
  ExerciseGuide? guideFor(Exercise exercise) {
    return getGuide(exercise, null, null);
  }

  /// Returns the guide matching a workout, or null if none found.
  ExerciseGuide? guideForWorkout(Workout workout) {
    if (workout.exercises.isEmpty) return null;
    return getGuide(workout.exercises.first, workout, null);
  }
}
