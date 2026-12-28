import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/storage_service.dart';

import '../../domain/entities/body_tracker.dart';
import '../model/body_tracker_model.dart';

class BodyTrackerDataSource {
  const BodyTrackerDataSource(this._storage);

  final StorageService _storage;

  Future<List<BodyMetric>> fetchMetrics() async {
    final raw = await _storage.read(AppConstants.keyBodyMetrics);
    if (raw is! List) return [];
    final metrics = raw
        .whereType<Map>()
        .map(
          (item) => BodyTrackerModel.fromJson(
            Map<String, dynamic>.from(item),
          ).toEntity(),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return metrics;
  }

  Future<void> saveMetrics(List<BodyMetric> metrics) {
    return _storage.write(
      AppConstants.keyBodyMetrics,
      metrics.map((item) => BodyTrackerModel.fromEntity(item).toJson()).toList(),
    );
  }
}
