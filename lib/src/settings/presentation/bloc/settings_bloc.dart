import 'package:calis/core/constant/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/settings/domain/use_cases/get_settings.dart';
import 'package:calis/src/settings/domain/use_cases/update_settings.dart';
import 'settings_event.dart';
import 'settings_state.dart';

/// Holds shared app settings and the actions that change them.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetSettingsUseCase getSettings;
  final UpdateSettingsUseCase updateSettings;

  SettingsBloc({
    required this.getSettings,
    required this.updateSettings,
  }) : super(const SettingsState(status: LoadStatus.loading)) {
    on<SettingsRequested>((event, emit) async {
      try {
        emit(state.copyWith(status: LoadStatus.loading));
        final settings = await getSettings();
        emit(SettingsState(status: LoadStatus.loaded, settings: settings));
      } catch (error) {
        if (error is Exception) {
          emit(state.copyWith(status: LoadStatus.failure));
        } else {
          rethrow;
        }
      }
    });
  }
}
