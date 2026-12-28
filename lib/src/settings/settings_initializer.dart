import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/settings/domain/repositories/settings_repository.dart';

import 'data/data_source/settings_data_source.dart';
import 'data/repositories/settings_repository_implementation.dart';
import 'domain/use_cases/get_settings.dart' as get_uc;
import 'domain/use_cases/update_settings.dart' as update_uc;
import 'presentation/bloc/settings_bloc.dart';

/// Builds the settings data layer, use cases and bloc.
class SettingsInitializer {
  SettingsInitializer({required StorageService storage}) {
    final dataSource = SettingsDataSource(storage);
    repository = SettingsRepositoryImplementation(dataSource);
    getSettings = () => get_uc.getSettings(repository);
    updateSettings = (settings) => update_uc.updateSettings(repository, settings);
  }

  late final SettingsRepository repository;
  late final get_uc.GetSettingsUseCase getSettings;
  late final update_uc.UpdateSettingsUseCase updateSettings;

  Future<SettingsBloc> createBloc() async {
    return SettingsBloc(
      getSettings: getSettings,
      updateSettings: updateSettings,
    );
  }
}
