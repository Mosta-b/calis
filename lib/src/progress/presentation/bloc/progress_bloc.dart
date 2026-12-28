import 'package:calis/core/constant/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/progress/domain/use_cases/add_session.dart' as add_uc;
import 'package:calis/src/progress/domain/use_cases/get_sessions.dart' as get_uc;
import 'progress_event.dart';
import 'progress_state.dart';

/// Holds workout session history and the actions that change it.
class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  final get_uc.GetSessionsUseCase getSessions;
  final add_uc.AddSessionUseCase addSession;

  ProgressBloc({
    required this.getSessions,
    required this.addSession,
  }) : super(const ProgressState(status: LoadStatus.loading)) {
    on<ProgressRequested>((event, emit) async {
      try {
        emit(state.copyWith(status: LoadStatus.loading));
        final sessions = await getSessions();
        emit(ProgressState(status: LoadStatus.loaded, sessions: sessions));
      } catch (error) {
        if (error is Exception) {
          emit(state.copyWith(status: LoadStatus.failure));
        } else {
          rethrow;
        }
      }
    });
  }

  /// Records a finished workout session once the user finishes a workout.
  Future<void> addWorkoutSession(WorkoutSession session) async {
    try {
      await addSession(session);
      add(const ProgressRequested());
    } catch (_) {
      return;
    }
  }
}
