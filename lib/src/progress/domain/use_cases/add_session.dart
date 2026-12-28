import '../entities/progress.dart';
import '../repositories/progress_repository.dart';

typedef AddSessionUseCase = Future<void> Function(WorkoutSession session);

/// Records a finished workout session once the user finishes a workout.
Future<void> addSession(ProgressRepository repository, WorkoutSession session) async {
  return repository.addSession(session);
}
