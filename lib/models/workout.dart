import '../utils/formatters.dart';

enum WorkoutLevel { beginner, intermediate, advanced }

enum ExerciseKind { reps, timed }

/// One movement inside a workout.
///
/// A rep-based set waits for the user to mark it done. A timed set counts down
/// and moves to rest by itself.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.kind,
    required this.sets,
    required this.restSeconds,
    this.libraryId,
    this.reps = 0,
    this.seconds = 0,
    this.cue = '',
  });

  final String id;

  /// Link to the exercise library entry. That entry gives the picture, muscles
  /// and tutorial video for this movement.
  final String? libraryId;

  final String name;
  final ExerciseKind kind;
  final int sets;
  final int reps;
  final int seconds;
  final int restSeconds;
  final String cue;

  bool get isTimed => kind == ExerciseKind.timed;

  /// Estimated time for this movement, including rest between its sets.
  int get estimatedSeconds {
    final workPerSet = isTimed ? seconds : reps * 3;
    return sets * workPerSet + (sets - 1) * restSeconds;
  }

  String get targetShort => isTimed ? '${seconds}s' : '$reps reps';

  String get prescription =>
      isTimed ? '$sets × ${formatClock(seconds)}' : '$sets × $reps reps';

  String get restLabel =>
      restSeconds == 0 ? 'No rest' : 'Rest ${formatClock(restSeconds)}';

  Exercise copyWith({
    String? id,
    String? libraryId,
    String? name,
    ExerciseKind? kind,
    int? sets,
    int? reps,
    int? seconds,
    int? restSeconds,
    String? cue,
  }) {
    return Exercise(
      id: id ?? this.id,
      libraryId: libraryId ?? this.libraryId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      restSeconds: restSeconds ?? this.restSeconds,
      cue: cue ?? this.cue,
    );
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'libraryId': libraryId,
    'name': name,
    'kind': kind.name,
    'sets': sets,
    'reps': reps,
    'seconds': seconds,
    'restSeconds': restSeconds,
    'cue': cue,
  };
}

/// A complete workout plan. Ready plans use bundled assets; user-made plans
/// point at media files copied into the app's private storage.
class Workout {
  const Workout({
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
  });

  final String id;
  final String title;
  final String summary;
  final WorkoutLevel level;
  final List<Exercise> exercises;
  final bool isCustom;

  /// Bundled picture path (ready plans and copies of ready plans).
  final String? coverAsset;

  /// App-private picture path, relative to the app data folder.
  final String? coverFile;

  /// Bundled video path.
  final String? videoAsset;

  /// App-private video path, relative to the app data folder.
  final String? videoFile;

  final DateTime createdAt;

  bool get hasCover => coverAsset != null || coverFile != null;
  bool get hasVideo => videoAsset != null || videoFile != null;

  int get totalSets => exercises.fold(0, (sum, item) => sum + item.sets);

  int get estimatedSeconds =>
      exercises.fold(0, (sum, item) => sum + item.estimatedSeconds);

  int get estimatedMinutes {
    final minutes = (estimatedSeconds / 60).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  Workout copyWith({
    String? id,
    String? title,
    String? summary,
    WorkoutLevel? level,
    List<Exercise>? exercises,
    bool? isCustom,
    String? coverAsset,
    String? coverFile,
    String? videoAsset,
    String? videoFile,
    DateTime? createdAt,
  }) {
    return Workout(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      level: level ?? this.level,
      exercises: exercises ?? this.exercises,
      isCustom: isCustom ?? this.isCustom,
      coverAsset: coverAsset ?? this.coverAsset,
      coverFile: coverFile ?? this.coverFile,
      videoAsset: videoAsset ?? this.videoAsset,
      videoFile: videoFile ?? this.videoFile,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Workout.fromJson(Map<String, dynamic> json) {
    final levelName = json['level'] as String? ?? WorkoutLevel.beginner.name;
    final level = WorkoutLevel.values.firstWhere(
      (value) => value.name == levelName,
      orElse: () => WorkoutLevel.beginner,
    );
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return Workout(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'My workout',
      summary: json['summary'] as String? ?? '',
      level: level,
      exercises: rawExercises
          .whereType<Map<String, dynamic>>()
          .map(Exercise.fromJson)
          .toList(growable: false),
      isCustom: json['isCustom'] as bool? ?? true,
      coverAsset: json['coverAsset'] as String?,
      coverFile: json['coverFile'] as String?,
      videoAsset: json['videoAsset'] as String?,
      videoFile: json['videoFile'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'summary': summary,
    'level': level.name,
    'exercises': exercises.map((item) => item.toJson()).toList(),
    'isCustom': isCustom,
    'coverAsset': coverAsset,
    'coverFile': coverFile,
    'videoAsset': videoAsset,
    'videoFile': videoFile,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };
}
