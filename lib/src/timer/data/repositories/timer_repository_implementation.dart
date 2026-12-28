import 'package:calis/src/settings/domain/repositories/settings_repository.dart';

import '../../domain/entities/timer.dart';
import '../../domain/repositories/timer_repository.dart';
import '../data_source/timer_data_source.dart';
import '../model/timer_model.dart';

class TimerRepositoryImplementation implements TimerRepository {
  const TimerRepositoryImplementation(this._dataSource, this._settingsRepository);

  final TimerDataSource _dataSource;
  final SettingsRepository _settingsRepository;

  @override
  Future<TimerData> getTimer() async {
    final settings = await _settingsRepository.getSettings();
    return TimerData(
      config: TimerModel.fromSettings(settings).toConfig(),
      presets: _dataSource.fetchPresets(),
    );
  }

  @override
  Future<void> saveConfig(TimerConfig config) async {
    final current = await _settingsRepository.getSettings();
    final next = TimerModel.fromConfig(config).applyTo(current);
    await _settingsRepository.saveSettings(next);
  }
}
