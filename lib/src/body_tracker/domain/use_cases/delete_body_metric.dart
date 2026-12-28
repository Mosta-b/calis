import '../repositories/body_tracker_repository.dart';

typedef DeleteMetricUseCase = Future<void> Function(String id);

/// Removes one body check-in and refreshes the list.
Future<void> deleteMetric(BodyTrackerRepository repository, String id) async {
  return repository.deleteMetric(id);
}
