import 'package:calis/core/constant/app_constants.dart';
import 'package:calis/core/services/storage_service.dart';

import '../../domain/entities/settings.dart';
import '../model/settings_model.dart';

class SettingsDataSource {
  const SettingsDataSource(this._storage);

  final StorageService _storage;

  Future<AppSettings> fetchSettings() async {
    final raw = await _storage.read(AppConstants.keySettings);
    if (raw is Map) {
      return SettingsModel.fromJson(
        Map<String, dynamic>.from(raw),
      ).toEntity();
    }
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) {
    return _storage.write(
      AppConstants.keySettings,
      SettingsModel.fromEntity(settings).toJson(),
    );
  }
}
