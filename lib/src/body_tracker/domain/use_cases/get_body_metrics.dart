import '../entities/body_tracker.dart';
import '../repositories/body_tracker_repository.dart';

typedef GetBodyMetricsUseCase = Future<List<BodyMetric>> Function();

/// Reads the newest body check-ins first.
Future<List<BodyMetric>> getBodyMetrics(BodyTrackerRepository repository) {
  return repository.getMetrics();
}
