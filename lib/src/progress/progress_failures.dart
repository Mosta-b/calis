/// Failure types for the progress feature.
sealed class ProgressFailure implements Exception {
  const ProgressFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProgressLoadFailure extends ProgressFailure {
  const ProgressLoadFailure([super.message = 'Could not load progress.']);
}

class SessionSaveFailure extends ProgressFailure {
  const SessionSaveFailure([super.message = 'Could not save the session.']);
}
