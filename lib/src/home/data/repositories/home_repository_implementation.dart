import '../../domain/entities/home.dart';
import '../../domain/repositories/home_repository.dart';
import '../data_source/home_data_source.dart';

class HomeRepositoryImplementation implements HomeRepository {
  const HomeRepositoryImplementation(this._dataSource);

  final HomeDataSource _dataSource;

  @override
  Future<HomeOverview> getOverview() async {
    final data = await _dataSource.fetchOverview();
    return HomeOverview.from(
      readyWorkouts: data.readyWorkouts,
      allWorkouts: data.allWorkouts,
      sessions: data.sessions,
      settings: data.settings,
    );
  }
}
