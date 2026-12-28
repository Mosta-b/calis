/// Failure types for the body tracker feature.
sealed class BodyTrackerFailure implements Exception {
  const BodyTrackerFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class BodyMetricsLoadFailure extends BodyTrackerFailure {
  const BodyMetricsLoadFailure([super.message = 'Could not load check-ins.']);
}

class BodyMetricSaveFailure extends BodyTrackerFailure {
  const BodyMetricSaveFailure([super.message = 'Could not save the check-in.']);
}

class BodyMetricDeleteFailure extends BodyTrackerFailure {
  const BodyMetricDeleteFailure([
    super.message = 'Could not delete the check-in.',
  ]);
}
