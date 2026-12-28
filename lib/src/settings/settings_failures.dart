/// Failure types for the settings feature.
sealed class SettingsFailure implements Exception {
  const SettingsFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class SettingsLoadFailure extends SettingsFailure {
  const SettingsLoadFailure([super.message = 'Could not load settings.']);
}

class SettingsSaveFailure extends SettingsFailure {
  const SettingsSaveFailure([super.message = 'Could not save settings.']);
}
