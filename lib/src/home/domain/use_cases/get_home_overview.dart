import '../repositories/home_repository.dart';
import '../entities/home.dart';

typedef GetHomeOverviewUseCase = Future<HomeOverview> Function();

/// Builds the Today overview from plans, sessions and settings.
Future<HomeOverview> getOverview(HomeRepository repository) {
  return repository.getOverview();
}
