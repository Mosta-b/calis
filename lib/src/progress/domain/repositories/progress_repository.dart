import '../entities/progress.dart';

abstract class ProgressRepository {
  /// Most recent session first.
  Future<List<WorkoutSession>> getSessions();

  Future<void> addSession(WorkoutSession session);
}
