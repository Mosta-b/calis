import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';

/// All progress rules live here so the screens stay simple and the logic is
/// easy to test.
class ProgressMath {
  const ProgressMath._();

  /// Sessions needed at a level before the path moves to the next stage.
  static const int beginnerStageTarget = 3;
  static const int intermediateStageTarget = 3;

  static int completedAtLevel(
    Iterable<WorkoutSession> sessions,
    WorkoutLevel level,
  ) {
    return sessions.where((session) => session.level == level).length;
  }

  /// 0 = beginner, 1 = intermediate, 2 = advanced.
  ///
  /// Complete three beginner sessions to reach intermediate, then three
  /// intermediate sessions to reach advanced. Any plan stays available early.
  static int stageIndexFor(Iterable<WorkoutSession> sessions) {
    final beginner = completedAtLevel(sessions, WorkoutLevel.beginner);
    if (beginner < beginnerStageTarget) return 0;
    final intermediate = completedAtLevel(sessions, WorkoutLevel.intermediate);
    if (intermediate < intermediateStageTarget) return 1;
    return 2;
  }

  static WorkoutLevel stageLevelFor(Iterable<WorkoutSession> sessions) =>
      WorkoutLevel.values[stageIndexFor(sessions)];

  /// How many sessions are done in the current stage, and how many are needed.
  static int stageDoneFor(Iterable<WorkoutSession> sessions) {
    final stage = stageIndexFor(sessions);
    if (stage == 0) {
      final done = completedAtLevel(sessions, WorkoutLevel.beginner);
      return done > beginnerStageTarget ? beginnerStageTarget : done;
    }
    if (stage == 1) {
      final done = completedAtLevel(sessions, WorkoutLevel.intermediate);
      return done > intermediateStageTarget ? intermediateStageTarget : done;
    }
    return completedAtLevel(sessions, WorkoutLevel.advanced);
  }

  static int stageTargetFor(int stage) {
    if (stage == 0) return beginnerStageTarget;
    if (stage == 1) return intermediateStageTarget;
    return 0; // Open-ended advanced stage.
  }

  /// The next ready plan for the current stage: the least completed plan in
  /// that level, with ties resolved by the library order.
  static Workout recommendedWorkout(
    List<Workout> readyWorkouts,
    Iterable<WorkoutSession> sessions,
  ) {
    if (readyWorkouts.isEmpty) {
      throw StateError('At least one ready workout is required.');
    }
    final level = stageLevelFor(sessions);
    var candidates = readyWorkouts
        .where((workout) => !workout.isCustom && workout.level == level)
        .toList();
    if (candidates.isEmpty) candidates = List.of(readyWorkouts);

    final counts = <String, int>{};
    for (final session in sessions) {
      counts[session.workoutId] = (counts[session.workoutId] ?? 0) + 1;
    }

    Workout best = candidates.first;
    var bestCount = counts[best.id] ?? 0;
    for (final candidate in candidates.skip(1)) {
      final count = counts[candidate.id] ?? 0;
      if (count < bestCount) {
        best = candidate;
        bestCount = count;
      }
    }
    return best;
  }

  static int doneCount(Iterable<WorkoutSession> sessions, String workoutId) {
    return sessions.where((session) => session.workoutId == workoutId).length;
  }

  static DateTime dayOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime startOfWeek(DateTime date) {
    final day = dayOnly(date);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  /// Monday through Sunday of the week that contains [now].
  static List<DateTime> weekDays(DateTime now) {
    final start = startOfWeek(now);
    return List.generate(7, (index) => start.add(Duration(days: index)));
  }

  static int sessionsOnDay(Iterable<WorkoutSession> sessions, DateTime day) {
    final target = dayOnly(day);
    return sessions.where((session) {
      return dayOnly(session.completedAt) == target;
    }).length;
  }

  static int weeklyCount(Iterable<WorkoutSession> sessions, {DateTime? now}) {
    final days = weekDays(now ?? DateTime.now());
    final start = days.first;
    final end = days.last.add(const Duration(days: 1));
    return sessions.where((session) {
      final at = session.completedAt;
      return !at.isBefore(start) && at.isBefore(end);
    }).length;
  }

  /// Consecutive days with at least one session. If today is still empty, the
  /// streak from yesterday stays alive until the day ends.
  static int currentStreak(Iterable<WorkoutSession> sessions, {DateTime? now}) {
    final activeDays = sessions
        .map((session) => dayOnly(session.completedAt))
        .toSet();
    var cursor = dayOnly(now ?? DateTime.now());
    if (!activeDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int totalSeconds(Iterable<WorkoutSession> sessions) {
    return sessions.fold(0, (sum, session) => sum + session.durationSeconds);
  }

  static int totalSets(Iterable<WorkoutSession> sessions) {
    return sessions.fold(0, (sum, session) => sum + session.completedSets);
  }
}
