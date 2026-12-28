import 'package:calis/src/settings/domain/repositories/settings_repository.dart';

import 'data/data_source/timer_data_source.dart';
import 'data/repositories/timer_repository_implementation.dart';
import 'domain/repositories/timer_repository.dart';
import 'domain/use_cases/get_timer.dart' as get_uc;
import 'domain/use_cases/save_timer.dart' as save_uc;
import 'presentation/bloc/timer_bloc.dart';

/// Builds the timer data layer, use cases and bloc.
class TimerInitializer {
  TimerInitializer({
    required SettingsRepository settingsRepository,
  }) {
    const dataSource = TimerDataSource();
    repository = TimerRepositoryImplementation(dataSource, settingsRepository);
    getTimer = () => get_uc.getTimer(repository);
    saveTimer = (config) => save_uc.saveTimer(repository, config);
  }

  late final TimerRepository repository;
  late final get_uc.GetTimerConfigUseCase getTimer;
  late final save_uc.SaveTimerConfigUseCase saveTimer;

  Future<TimerBloc> createBloc() async {
    return TimerBloc(
      getTimer: getTimer,
      saveTimer: saveTimer,
    );
  }
}
