import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/storage_service.dart';

import '../../domain/entities/progress.dart';
import '../model/progress_model.dart';

class ProgressDataSource {
  const ProgressDataSource(this._storage);

  final StorageService _storage;

  Future<List<WorkoutSession>> fetchSessions() async {
    final raw = await _storage.read(AppConstants.keySessions);
    if (raw is! List) return [];
    final sessions = raw
        .whereType<Map>()
        .map(
          (item) =>
              ProgressModel.fromJson(Map<String, dynamic>.from(item)).toEntity(),
        )
        .toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return sessions;
  }

  Future<void> saveSessions(List<WorkoutSession> sessions) {
    return _storage.write(
      AppConstants.keySessions,
      sessions.map((item) => ProgressModel.fromEntity(item).toJson()).toList(),
    );
  }
}
