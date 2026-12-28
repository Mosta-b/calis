import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';

/// JSON mapping for a saved [WorkoutSession].
class ProgressModel {
  const ProgressModel({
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

  factory ProgressModel.fromEntity(WorkoutSession session) {
    return ProgressModel(
      id: session.id,
      workoutId: session.workoutId,
      workoutTitle: session.workoutTitle,
      level: session.level,
      completedAt: session.completedAt,
      durationSeconds: session.durationSeconds,
      completedSets: session.completedSets,
      totalSets: session.totalSets,
    );
  }

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    final levelName = json['level'] as String? ?? WorkoutLevel.beginner.name;
    final level = WorkoutLevel.values.firstWhere(
      (value) => value.name == levelName,
      orElse: () => WorkoutLevel.beginner,
    );
    return ProgressModel(
      id: json['id'] as String? ?? '',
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

  WorkoutSession toEntity() {
    return WorkoutSession(
      id: id,
      workoutId: workoutId,
      workoutTitle: workoutTitle,
      level: level,
      completedAt: completedAt,
      durationSeconds: durationSeconds,
      completedSets: completedSets,
      totalSets: totalSets,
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
