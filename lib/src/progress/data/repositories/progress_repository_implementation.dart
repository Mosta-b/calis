import '../../domain/entities/progress.dart';
import '../../domain/repositories/progress_repository.dart';
import '../data_source/progress_data_source.dart';

class ProgressRepositoryImplementation implements ProgressRepository {
  const ProgressRepositoryImplementation(this._dataSource);

  final ProgressDataSource _dataSource;

  @override
  Future<List<WorkoutSession>> getSessions() => _dataSource.fetchSessions();

  @override
  Future<void> addSession(WorkoutSession session) async {
    final sessions = await _dataSource.fetchSessions();
    sessions.insert(0, session);
    sessions.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    await _dataSource.saveSessions(sessions);
  }
}
