/// Small user preferences. Everything else lives with the workouts themselves.
class AppSettings {
  const AppSettings({
    this.weeklyGoal = 4,
    this.timerWork = 30,
    this.timerRest = 15,
    this.timerRounds = 8,
  });

  final int weeklyGoal;
  final int timerWork;
  final int timerRest;
  final int timerRounds;

  AppSettings copyWith({
    int? weeklyGoal,
    int? timerWork,
    int? timerRest,
    int? timerRounds,
  }) {
    return AppSettings(
      weeklyGoal: weeklyGoal ?? this.weeklyGoal,
      timerWork: timerWork ?? this.timerWork,
      timerRest: timerRest ?? this.timerRest,
      timerRounds: timerRounds ?? this.timerRounds,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    int read(String key, int fallback, int min, int max) {
      final value = (json[key] as num?)?.toInt() ?? fallback;
      return value.clamp(min, max);
    }

    return AppSettings(
      weeklyGoal: read('weeklyGoal', 4, 1, 14),
      timerWork: read('timerWork', 30, 5, 600),
      timerRest: read('timerRest', 15, 0, 600),
      timerRounds: read('timerRounds', 8, 1, 50),
    );
  }

  Map<String, dynamic> toJson() => {
    'weeklyGoal': weeklyGoal,
    'timerWork': timerWork,
    'timerRest': timerRest,
    'timerRounds': timerRounds,
  };
}
