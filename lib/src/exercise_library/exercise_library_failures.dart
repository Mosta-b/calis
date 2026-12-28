/// Failure types for the exercise library feature.
sealed class ExerciseLibraryFailure implements Exception {
  const ExerciseLibraryFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class GuideNotFoundFailure extends ExerciseLibraryFailure {
  const GuideNotFoundFailure([super.message = 'This exercise has no guide yet.']);
}
