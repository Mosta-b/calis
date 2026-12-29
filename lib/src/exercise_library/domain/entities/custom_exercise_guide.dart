/// One exercise move the user created by hand.
///
/// Custom guides behave like library guides in search and picker tiles, but
/// they have no bundled YouTube tutorial and no real picture. The thumbnail is
/// a generated placeholder that carries the move name.
class CustomExerciseGuide {
  const CustomExerciseGuide({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    this.secondaryMuscles = const [],
    this.cue = '',
    this.videoId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final String cue;
  final String? videoId;
  final DateTime createdAt;

  String get videoTitle => name;
  String get videoAuthor => 'My library';
  int get videoSeconds => 0;

  List<String> get primaryMuscles => [primaryMuscle];
  List<String> get allMuscles => [primaryMuscle, ...secondaryMuscles];

  bool get isPlaceholderVideo => videoId == null || videoId!.isEmpty;

  bool hasMuscle(String filterId) {
    if (filterId == 'all') return true;
    final lower = primaryMuscle.toLowerCase();
    final secondary = secondaryMuscles
        .map((m) => m.toLowerCase())
        .toSet();
    return lower == filterId || secondary.contains(filterId);
  }

  List<String> get aliases => [];

  String get equipment => primaryMuscle;
  String get thumbnailUrl =>
      videoId != null && videoId!.isNotEmpty
          ? 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg'
          : 'https://i.ytimg.com/vi/0/hqdefault.jpg';
  List<String> get cues => cue.isNotEmpty ? [cue] : const [];

  String get idOut => id;
  String get nameOut => name;
}
