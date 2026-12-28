import 'package:equatable/equatable.dart';

/// Events for the shared app settings feature.
sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
}

/// Requests a fresh read of the saved preferences.
class SettingsRequested extends SettingsEvent {
  const SettingsRequested();

  @override
  List<Object?> get props => const [];
}
