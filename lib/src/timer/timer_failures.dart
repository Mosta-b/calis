/// Failure types for the timer feature.
sealed class TimerFailure implements Exception {
  const TimerFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class TimerLoadFailure extends TimerFailure {
  const TimerLoadFailure([super.message = 'Could not load timer settings.']);
}

class TimerSaveFailure extends TimerFailure {
  const TimerSaveFailure([super.message = 'Could not save timer settings.']);
}
