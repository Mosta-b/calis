import 'package:calis/src/workouts/domain/entities/workout.dart';

/// A saved training session. Partial sessions are saved when the user finishes
/// early after completing at least one set.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutTitle,
    required this.level,
    required this.completedAt,
    required this.durationSeconds,
    required this.completedSets,
    required this.totalSets,
  });

  final String id;
  final String workoutId;
  final String workoutTitle;
  final WorkoutLevel level;
  final DateTime completedAt;
  final int durationSeconds;
  final int completedSets;
  final int totalSets;

  bool get isComplete => totalSets > 0 && completedSets >= totalSets;

  double get completionRate =>
      totalSets == 0 ? 1 : (completedSets / totalSets).clamp(0, 1).toDouble();
}
