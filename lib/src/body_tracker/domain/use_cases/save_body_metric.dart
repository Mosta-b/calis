import '../entities/body_tracker.dart';
import '../repositories/body_tracker_repository.dart';

typedef SaveMetricUseCase = Future<void> Function(BodyMetric metric);

/// Records one body check-in, replacing a day's previous entry if found.
Future<void> saveMetric(BodyTrackerRepository repository, BodyMetric metric) async {
  return repository.saveMetric(metric);
}
