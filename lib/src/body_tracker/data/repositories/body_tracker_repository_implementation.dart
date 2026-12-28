import '../../domain/entities/body_tracker.dart';
import '../../domain/repositories/body_tracker_repository.dart';
import '../data_source/body_tracker_data_source.dart';

class BodyTrackerRepositoryImplementation implements BodyTrackerRepository {
  const BodyTrackerRepositoryImplementation(this._dataSource);

  final BodyTrackerDataSource _dataSource;

  @override
  Future<List<BodyMetric>> getMetrics() => _dataSource.fetchMetrics();

  @override
  Future<void> saveMetric(BodyMetric metric) async {
    final metrics = await _dataSource.fetchMetrics();
    metrics.removeWhere(
      (item) => item.id == metric.id || item.isOn(metric.date),
    );
    metrics.add(metric);
    metrics.sort((a, b) => b.date.compareTo(a.date));
    await _dataSource.saveMetrics(metrics);
  }

  @override
  Future<void> deleteMetric(String id) async {
    final metrics = await _dataSource.fetchMetrics();
    final before = metrics.length;
    metrics.removeWhere((item) => item.id == id);
    if (metrics.length == before) return;
    await _dataSource.saveMetrics(metrics);
  }
}
