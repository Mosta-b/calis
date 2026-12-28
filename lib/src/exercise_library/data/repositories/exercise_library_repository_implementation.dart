import 'package:calis/src/workouts/domain/entities/workout.dart';

import '../../domain/entities/exercise_library.dart';
import '../../domain/repositories/exercise_library_repository.dart';
import '../data_source/exercise_library_data_source.dart';

class ExerciseLibraryRepositoryImplementation
    implements ExerciseLibraryRepository {
  ExerciseLibraryRepositoryImplementation(this._dataSource) {
    _guides = _dataSource
        .fetchGuides()
        .map((model) => model.toEntity())
        .toList(growable: false);
    _byId = {for (final guide in _guides) guide.id: guide};
    _byName = {
      for (final guide in _guides) ...{
        _normalize(guide.name): guide,
        for (final alias in guide.aliases) _normalize(alias): guide,
      },
    };
  }

  final ExerciseLibraryDataSource _dataSource;

  late final List<ExerciseGuide> _guides;
  late final Map<String, ExerciseGuide> _byId;
  late final Map<String, ExerciseGuide> _byName;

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
  List<ExerciseGuide> search({String query = '', String filterId = 'all'}) {
    final needle = _normalize(query);
    return _guides
        .where((guide) {
          if (!guide.hasMuscle(filterId)) return false;
          if (needle.isEmpty) return true;
          final haystack = [
            guide.name,
            ...guide.aliases,
            ...guide.allMuscles,
            guide.equipment,
          ].map(_normalize).join('|');
          return haystack.contains(needle);
        })
        .toList(growable: false);
  }

  static String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
