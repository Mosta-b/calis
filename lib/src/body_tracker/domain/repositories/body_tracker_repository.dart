import '../entities/body_tracker.dart';

abstract class BodyTrackerRepository {
  /// Newest date first. One entry per calendar day.
  Future<List<BodyMetric>> getMetrics();

  Future<void> saveMetric(BodyMetric metric);

  Future<void> deleteMetric(String id);
}
