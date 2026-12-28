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
}
