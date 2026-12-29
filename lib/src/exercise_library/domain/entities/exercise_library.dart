import 'package:flutter/foundation.dart';

/// One real movement in the Calis exercise library.
///
/// Each guide has a list of main muscles, extra muscles, short form cues and a
/// real YouTube tutorial. Pictures come from the tutorial thumbnail, so the
/// picture always matches the video.
@immutable
class ExerciseGuide {
  const ExerciseGuide({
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
    this.isCustom = false,
  });

  final String id;
  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String equipment;
  final List<String> cues;

  /// The YouTube video ID. The tutorial plays in an embedded player inside
  /// Calis. The thumbnail comes from the same video.
  final String videoId;
  final String videoTitle;
  final String videoAuthor;
  final int videoSeconds;

  /// Other names people use for this movement.
  final List<String> aliases;

  /// True for a move the user created. Custom moves can be deleted.
  final bool isCustom;

  String get thumbnailUrl =>
      videoId.isEmpty ? '' : 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
  String get watchUrl => 'https://www.youtube.com/watch?v=$videoId';

  String get defaultCue => cues.isEmpty ? '' : cues.first;

  List<String> get allMuscles => [...primaryMuscles, ...secondaryMuscles];

  bool hasMuscle(String filterId) {
    final muscles = allMuscles;
    if (filterId == 'all') return true;
    if (filterId != 'full-body' && muscles.contains('Full body')) return true;
    final filter = kMuscleFilters.firstWhere(
      (item) => item.id == filterId,
      orElse: () => kMuscleFilters.first,
    );
    return muscles.any(filter.muscles.contains);
  }
}

@immutable
class MuscleFilter {
  const MuscleFilter(this.id, this.label, this.muscles);

  final String id;
  final String label;
  final Set<String> muscles;
}

const List<MuscleFilter> kMuscleFilters = [
  MuscleFilter('all', 'All', {}),
  MuscleFilter('chest', 'Chest', {'Chest'}),
  MuscleFilter('back', 'Back', {'Lats', 'Upper back', 'Lower back'}),
  MuscleFilter('shoulders', 'Shoulders', {'Shoulders'}),
  MuscleFilter('arms', 'Arms', {'Biceps', 'Triceps'}),
  MuscleFilter('core', 'Core', {'Abs', 'Obliques', 'Hip flexors'}),
  MuscleFilter('glutes', 'Glutes', {'Glutes'}),
  MuscleFilter('legs', 'Legs', {
    'Quads',
    'Hamstrings',
    'Calves',
    'Hip flexors',
  }),
  MuscleFilter('full-body', 'Full body', {'Full body'}),
];

/// The full library: guides plus the filter chips shown on the picker page.
@immutable
class ExerciseLibraryCatalog {
  const ExerciseLibraryCatalog({required this.guides, required this.filters});

  final List<ExerciseGuide> guides;
  final List<MuscleFilter> filters;
}
