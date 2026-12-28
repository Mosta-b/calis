import '../entities/settings.dart';
import '../repositories/settings_repository.dart';

typedef UpdateSettingsUseCase = Future<void> Function(AppSettings settings);

/// Saves new preferences and updates the state right away.
Future<void> updateSettings(SettingsRepository repository, AppSettings settings) async {
  return repository.saveSettings(settings);
}
