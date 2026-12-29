import 'package:calis/core/services/storage_service.dart';

import '../../domain/entities/custom_exercise_guide.dart';
import '../../domain/entities/exercise_library.dart';
import '../../domain/repositories/exercise_library_repository.dart';
import '../data_source/exercise_library_data_source.dart';
import '../storage/custom_exercise_storage.dart';
import '../../../workouts/domain/entities/workout.dart';

class ExerciseLibraryRepositoryImplementation
    implements ExerciseLibraryRepository {
  ExerciseLibraryRepositoryImplementation({StorageService? storage})
    : _customStorage = storage == null ? null : CustomExerciseStorage(storage) {
    _builtIn = ExerciseLibraryDataSource()
        .fetchGuides()
        .map((model) => model.toEntity())
        .toList(growable: false);
    _rebuild();
  }

  final CustomExerciseStorage? _customStorage;
  late final List<ExerciseGuide> _builtIn;
  List<CustomExerciseGuide> _custom = const [];
  Future<void>? _loading;
  bool _loaded = false;
  List<ExerciseGuide> _guides = const [];
  Map<String, ExerciseGuide> _byId = const {};
  Map<String, ExerciseGuide> _byName = const {};

  void _rebuild() {
    _guides = [for (final guide in _custom) _fromCustom(guide), ..._builtIn];
    _byId = {for (final guide in _guides) guide.id: guide};
    _byName = {
      for (final guide in _guides)
        ...{
          _normalize(guide.name): guide,
          for (final alias in guide.aliases) _normalize(alias): guide,
        },
    };
  }

  Future<void> _ensureLoaded() {
    if (_loaded) return Future.value();
    return _loading ??= _loadCustom();
  }

  Future<void> _loadCustom() async {
    final storage = _customStorage;
    if (storage != null) {
      try {
        _custom = await storage.readCustomExerciseGuides();
      } catch (_) {
        _custom = const [];
      }
    }
    _loaded = true;
    _rebuild();
  }

  ExerciseGuide _fromCustom(CustomExerciseGuide guide) {
    return ExerciseGuide(
      id: guide.id,
      name: guide.name,
      primaryMuscles: guide.primaryMuscles,
      secondaryMuscles: guide.secondaryMuscles,
      equipment: 'Bodyweight',
      cues: guide.cues,
      videoId: guide.videoId ?? '',
      videoTitle: guide.name,
      videoAuthor: 'My library',
      videoSeconds: 0,
      isCustom: true,
    );
  }

  @override
  Future<void> loadCustomGuides() => _ensureLoaded();

  @override
  Future<void> addCustomGuide(CustomExerciseGuide guide) async {
    await _ensureLoaded();
    final storage = _customStorage;
    if (storage != null) await storage.writeCustomExerciseGuide(guide);
    final index = _custom.indexWhere((item) => item.id == guide.id);
    if (index == -1) {
      _custom = [guide, ..._custom];
    } else {
      _custom = [..._custom]..[index] = guide;
    }
    _rebuild();
  }

  @override
  Future<void> deleteCustomGuide(String guideId) async {
    await _ensureLoaded();
    final storage = _customStorage;
    if (storage != null) await storage.deleteCustomExerciseGuide(guideId);
    _custom = _custom.where((item) => item.id != guideId).toList();
    _rebuild();
  }

  @override
  ExerciseLibraryCatalog getCatalog() =>
      ExerciseLibraryCatalog(guides: _guides, filters: kMuscleFilters);

  @override
  ExerciseGuide? byId(String id) => _byId[id];

  @override
  ExerciseGuide? byName(String name) => _byName[_normalize(name)];

  @override
  ExerciseGuide? guideFor(Exercise exercise) {
    final id = exercise.libraryId;
    if (id != null) {
      final guide = _byId[id];
      if (guide != null) return guide;
    }
    return _byName[_normalize(exercise.name)];
  }

  @override
  ExerciseGuide? guideForWorkout(Workout workout) {
    for (final exercise in workout.exercises) {
      final guide = guideFor(exercise);
      if (guide != null) return guide;
    }
    return null;
  }

  @override
  List<ExerciseGuide> search({
    String query = '',
    String filterId = 'all',
  }) {
    final needle = _normalize(query);
    return _guides.where((guide) {
      if (!guide.hasMuscle(filterId)) return false;
      if (needle.isEmpty) return true;
      final haystack = [
        guide.name,
        ...guide.aliases,
        ...guide.allMuscles,
        guide.equipment,
      ].map(_normalize).join('|');
      return haystack.contains(needle);
    }).toList();
  }

  static String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
