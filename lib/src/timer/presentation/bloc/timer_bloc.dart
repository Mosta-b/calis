import 'package:calis/core/constant/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/timer/domain/entities/timer.dart';
import 'package:calis/src/timer/domain/use_cases/get_timer.dart';
import 'package:calis/src/timer/domain/use_cases/save_timer.dart';
import 'timer_event.dart';
import 'timer_state.dart';

/// Holds interval timer configuration, presets, and the actions that change them.
class TimerBloc extends Bloc<TimerEvent, TimerState> {
  final GetTimerConfigUseCase getTimer;
  final SaveTimerConfigUseCase saveTimer;

  TimerBloc({
    required this.getTimer,
    required this.saveTimer,
  }) : super(const TimerState(status: LoadStatus.loading)) {
    on<TimerRequested>((event, emit) async {
      try {
        emit(state.copyWith(status: LoadStatus.loading));
        final config = await getTimer();
        emit(
            TimerState(
                status: LoadStatus.loaded,
                config: config,
                presets: const []));
      } catch (error) {
        if (error is Exception) {
          emit(state.copyWith(status: LoadStatus.failure));
        } else {
          rethrow;
        }
      }
    });
  }

  /// Stores the current timer configuration whenever the user saves changes.
  Future<void> saveConfig(TimerConfig config) async {
    try {
      await saveTimer(config);
      add(const TimerRequested());
    } catch (_) {
      return;
    }
  }
}
