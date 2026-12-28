import '../../domain/entities/exercise_library.dart';

/// Data-layer shape of one exercise guide.
class ExerciseGuideModel {
  const ExerciseGuideModel({
    required this.id,
    required this.name,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    required this.equipment,
    required this.cues,
    required this.videoId,
    required this.videoTitle,
    required this.videoAuthor,
    required this.videoSeconds,
    this.aliases = const [],
  });

  final String id;
  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String equipment;
  final List<String> cues;
  final String videoId;
  final String videoTitle;
  final String videoAuthor;
  final int videoSeconds;
  final List<String> aliases;

  ExerciseGuide toEntity() {
    return ExerciseGuide(
      id: id,
      name: name,
      primaryMuscles: primaryMuscles,
      secondaryMuscles: secondaryMuscles,
      equipment: equipment,
      cues: cues,
      videoId: videoId,
      videoTitle: videoTitle,
      videoAuthor: videoAuthor,
      videoSeconds: videoSeconds,
      aliases: aliases,
    );
  }
}
