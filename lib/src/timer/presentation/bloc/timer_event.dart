import 'package:equatable/equatable.dart';

/// Events for the interval timer settings.
sealed class TimerEvent extends Equatable {
  const TimerEvent();
}

/// Requests a fresh read of the timer values and presets.
class TimerRequested extends TimerEvent {
  const TimerRequested();

  @override
  List<Object?> get props => const [];
}
