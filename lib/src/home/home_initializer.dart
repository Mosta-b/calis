import 'package:calis/src/progress/domain/repositories/progress_repository.dart';
import 'package:calis/src/settings/domain/repositories/settings_repository.dart';
import 'package:calis/src/workouts/domain/repositories/workout_repository.dart';

import 'data/data_source/home_data_source.dart';
import 'data/repositories/home_repository_implementation.dart';
import 'domain/repositories/home_repository.dart';
import 'domain/use_cases/get_home_overview.dart' as get_uc;
import 'presentation/bloc/home_bloc.dart';

/// Builds the home data layer, use case and bloc.
class HomeInitializer {
  HomeInitializer({
    required WorkoutRepository workouts,
    required ProgressRepository progress,
    required SettingsRepository settings,
  }) {
    final dataSource = HomeDataSource(
      workouts: workouts,
      progress: progress,
      settings: settings,
    );
    repository = HomeRepositoryImplementation(dataSource);
    getOverview = () => get_uc.getOverview(repository);
  }

  late final HomeRepository repository;
  late final get_uc.GetHomeOverviewUseCase getOverview;

  Future<HomeBloc> createBloc() async {
    return HomeBloc(getOverview: getOverview);
  }
}
