import '../repositories/workout_repository.dart';

typedef ImportMediaUseCase = Future<String> Function(
    String sourcePath, {required bool isVideo});

/// Imports media for a workout and returns the relative path on success.
Future<String> importMedia(
  WorkoutRepository repository,
  String sourcePath, {
  required bool isVideo,
}) async {
  return repository.importMedia(sourcePath, isVideo: isVideo);
}
