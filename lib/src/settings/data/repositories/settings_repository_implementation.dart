import '../../domain/entities/settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../data_source/settings_data_source.dart';

class SettingsRepositoryImplementation implements SettingsRepository {
  const SettingsRepositoryImplementation(this._dataSource);

  final SettingsDataSource _dataSource;

  @override
  Future<AppSettings> getSettings() => _dataSource.fetchSettings();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _dataSource.saveSettings(settings);
}
