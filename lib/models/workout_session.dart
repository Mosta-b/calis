import 'workout.dart';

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

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    final levelName = json['level'] as String? ?? WorkoutLevel.beginner.name;
    final level = WorkoutLevel.values.firstWhere(
      (value) => value.name == levelName,
      orElse: () => WorkoutLevel.beginner,
    );
    return WorkoutSession(
      id: json['id'] as String,
      workoutId: json['workoutId'] as String? ?? '',
      workoutTitle: json['workoutTitle'] as String? ?? 'Workout',
      level: level,
      completedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['completedAt'] as num?)?.toInt() ?? 0,
      ),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      completedSets: (json['completedSets'] as num?)?.toInt() ?? 0,
      totalSets: (json['totalSets'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'workoutId': workoutId,
    'workoutTitle': workoutTitle,
    'level': level.name,
    'completedAt': completedAt.millisecondsSinceEpoch,
    'durationSeconds': durationSeconds,
    'completedSets': completedSets,
    'totalSets': totalSets,
  };
}
