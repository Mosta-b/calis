import 'package:calis/src/workouts/domain/entities/workout.dart';

/// JSON mapping for [Workout] and [Exercise].
class WorkoutModel {
  const WorkoutModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.level,
    required this.exercises,
    required this.isCustom,
    this.coverAsset,
    this.coverFile,
    this.videoAsset,
    this.videoFile,
    required this.createdAt,
    this.lastAccessedAt,
  });

  final String id;
  final String title;
  final String summary;
  final WorkoutLevel level;
  final List<Exercise> exercises;
  final bool isCustom;
  final String? coverAsset;
  final String? coverFile;
  final String? videoAsset;
  final String? videoFile;
  final DateTime createdAt;
  final DateTime? lastAccessedAt;

  factory WorkoutModel.fromEntity(Workout workout) {
    return WorkoutModel(
      id: workout.id,
      title: workout.title,
      summary: workout.summary,
      level: workout.level,
      exercises: workout.exercises,
      isCustom: workout.isCustom,
      coverAsset: workout.coverAsset,
      coverFile: workout.coverFile,
      videoAsset: workout.videoAsset,
      videoFile: workout.videoFile,
      createdAt: workout.createdAt,
      lastAccessedAt: workout.lastAccessedAt,
    );
  }

  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    final levelName = json['level'] as String? ?? WorkoutLevel.beginner.name;
    final level = WorkoutLevel.values.firstWhere(
      (value) => value.name == levelName,
      orElse: () => WorkoutLevel.beginner,
    );
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return WorkoutModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'My workout',
      summary: json['summary'] as String? ?? '',
      level: level,
      exercises: rawExercises
          .whereType<Map>()
          .map((item) => _exerciseFromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false),
      isCustom: json['isCustom'] as bool? ?? true,
      coverAsset: json['coverAsset'] as String?,
      coverFile: json['coverFile'] as String?,
      videoAsset: json['videoAsset'] as String?,
      videoFile: json['videoFile'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as num?)?.toInt() ?? 0,
      ),
      lastAccessedAt: json.containsKey('lastAccessedAt')
          ? DateTime.fromMillisecondsSinceEpoch(
              (json['lastAccessedAt'] as num?)?.toInt() ?? 0)
          : null,
    );
  }

  Workout toEntity() {
    return Workout(
      id: id,
      title: title,
      summary: summary,
      level: level,
      exercises: exercises,
      isCustom: isCustom,
      coverAsset: coverAsset,
      coverFile: coverFile,
      videoAsset: videoAsset,
      videoFile: videoFile,
      createdAt: createdAt,
      lastAccessedAt: lastAccessedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'level': level.name,
      'exercises': exercises.map(_exerciseToJson).toList(),
      'isCustom': isCustom,
      'coverAsset': coverAsset,
      'coverFile': coverFile,
      'videoAsset': videoAsset,
      'videoFile': videoFile,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastAccessedAt': lastAccessedAt?.millisecondsSinceEpoch,
    };
  }

}

Exercise _exerciseFromJson(Map<String, dynamic> json) {
  return Exercise(
    id: json['id'] as String? ?? '',
    libraryId: json['libraryId'] as String?,
    name: json['name'] as String? ?? 'Exercise',
    kind: (json['kind'] as String?) == 'timed'
        ? ExerciseKind.timed
        : ExerciseKind.reps,
    sets: (json['sets'] as num?)?.toInt() ?? 3,
    reps: (json['reps'] as num?)?.toInt() ?? 0,
    seconds: (json['seconds'] as num?)?.toInt() ?? 0,
    restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 60,
    cue: json['cue'] as String? ?? '',
  );
}

Map<String, dynamic> _exerciseToJson(Exercise exercise) => {
  'id': exercise.id,
  'libraryId': exercise.libraryId,
  'name': exercise.name,
  'kind': exercise.kind.name,
  'sets': exercise.sets,
  'reps': exercise.reps,
  'seconds': exercise.seconds,
  'restSeconds': exercise.restSeconds,
  'cue': exercise.cue,
};
