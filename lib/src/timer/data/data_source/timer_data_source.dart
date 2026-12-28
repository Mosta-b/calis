import '../../domain/entities/timer.dart';

/// Built-in interval presets. User values are stored in the settings feature.
class TimerDataSource {
  const TimerDataSource();

  List<TimerPreset> fetchPresets() => kTimerPresets;
}

const List<TimerPreset> kTimerPresets = [
  TimerPreset('Classic', 30, 15, 8),
  TimerPreset('Tabata', 20, 10, 8),
  TimerPreset('Power', 40, 20, 6),
  TimerPreset('Sprint', 15, 45, 6),
];
