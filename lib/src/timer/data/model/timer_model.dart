import 'package:calis/src/settings/domain/entities/settings.dart';

import '../../domain/entities/timer.dart';

/// Maps the timer values to and from the shared app settings.
class TimerModel {
  const TimerModel({
    required this.work,
    required this.rest,
    required this.rounds,
  });

  final int work;
  final int rest;
  final int rounds;

  factory TimerModel.fromSettings(AppSettings settings) {
    return TimerModel(
      work: settings.timerWork,
      rest: settings.timerRest,
      rounds: settings.timerRounds,
    );
  }

  factory TimerModel.fromConfig(TimerConfig config) {
    return TimerModel(work: config.work, rest: config.rest, rounds: config.rounds);
  }

  TimerConfig toConfig() => TimerConfig(work: work, rest: rest, rounds: rounds);

  AppSettings applyTo(AppSettings base) {
    return base.copyWith(timerWork: work, timerRest: rest, timerRounds: rounds);
  }
}
