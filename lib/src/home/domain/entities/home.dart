import 'package:calis/core/helpers/progress_math.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/settings/domain/entities/settings.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';

/// Everything the Today tab needs, built from plans, sessions and settings.
class HomeOverview {
  const HomeOverview({
    required this.nextWorkout,
    required this.stage,
    required this.stageLevel,
    required this.stageDone,
    required this.stageTarget,
    required this.streak,
    required this.weekCount,
    required this.weeklyGoal,
    required this.sessions,
    required this.allWorkouts,
    required this.now,
  });

  final Workout nextWorkout;
  final int stage;
  final WorkoutLevel stageLevel;
  final int stageDone;
  final int stageTarget;
  final int streak;
  final int weekCount;
  final int weeklyGoal;
  final List<WorkoutSession> sessions;
  final List<Workout> allWorkouts;
  final DateTime now;

  /// Ready and personal plans, except the one already shown as next.
  List<Workout> get explore => allWorkouts
      .where((workout) => workout.id != nextWorkout.id)
      .take(6)
      .toList(growable: false);

  factory HomeOverview.from({
    required List<Workout> readyWorkouts,
    required List<Workout> allWorkouts,
    required List<WorkoutSession> sessions,
    required AppSettings settings,
    DateTime? now,
  }) {
    final moment = now ?? DateTime.now();
    final stage = ProgressMath.stageIndexFor(sessions);
    return HomeOverview(
      nextWorkout: ProgressMath.recommendedWorkout(readyWorkouts, sessions),
      stage: stage,
      stageLevel: WorkoutLevel.values[stage],
      stageDone: ProgressMath.stageDoneFor(sessions),
      stageTarget: ProgressMath.stageTargetFor(stage),
      streak: ProgressMath.currentStreak(sessions, now: moment),
      weekCount: ProgressMath.weeklyCount(sessions, now: moment),
      weeklyGoal: settings.weeklyGoal,
      sessions: sessions,
      allWorkouts: allWorkouts,
      now: moment,
    );
  }
}
