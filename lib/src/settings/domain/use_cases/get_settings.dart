import '../entities/settings.dart';
import '../repositories/settings_repository.dart';

typedef GetSettingsUseCase = Future<AppSettings> Function();

/// Reads the latest saved preferences.
Future<AppSettings> getSettings(SettingsRepository repository) {
  return repository.getSettings();
}
