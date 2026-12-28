import '../repositories/workout_repository.dart';

typedef CleanupMediaUseCase = Future<void> Function(String? relativePath);

/// Cleans up the private media for a workout once the user deletes or edits it.
Future<void> cleanupMedia(
  WorkoutRepository repository,
  String? relativePath,
) async {
  return repository.cleanupMediaIfUnused(relativePath);
}
