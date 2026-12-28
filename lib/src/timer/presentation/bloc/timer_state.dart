import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/timer.dart';

class TimerState extends Equatable {
  const TimerState({
    this.status = LoadStatus.initial,
    this.config = const TimerConfig(),
    this.presets = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final TimerConfig config;
  final List<TimerPreset> presets;
  final String? errorMessage;

  TimerState copyWith({
    LoadStatus? status,
    TimerConfig? config,
    List<TimerPreset>? presets,
    String? errorMessage,
  }) {
    return TimerState(
      status: status ?? this.status,
      config: config ?? this.config,
      presets: presets ?? this.presets,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, config, presets, errorMessage];
}
