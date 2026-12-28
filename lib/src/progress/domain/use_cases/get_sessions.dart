import '../entities/progress.dart';
import '../repositories/progress_repository.dart';

typedef GetSessionsUseCase = Future<List<WorkoutSession>> Function();

/// Reads training sessions, newest first.
Future<List<WorkoutSession>> getSessions(ProgressRepository repository) {
  return repository.getSessions();
}

