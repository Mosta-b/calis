/// Work, rest and round values for the interval timer.
class TimerConfig {
  const TimerConfig({
    this.work = 30,
    this.rest = 15,
    this.rounds = 8,
  });

  final int work;
  final int rest;
  final int rounds;

  TimerConfig copyWith({int? work, int? rest, int? rounds}) {
    return TimerConfig(
      work: work ?? this.work,
      rest: rest ?? this.rest,
      rounds: rounds ?? this.rounds,
    );
  }
}

/// A named interval preset such as Classic or Tabata.
class TimerPreset {
  const TimerPreset(this.name, this.work, this.rest, this.rounds);

  final String name;
  final int work;
  final int rest;
  final int rounds;
}

/// Timer values and presets shown on the timer page.
class TimerData {
  const TimerData({required this.config, required this.presets});

  final TimerConfig config;
  final List<TimerPreset> presets;
}
