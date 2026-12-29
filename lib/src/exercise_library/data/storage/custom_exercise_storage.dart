import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/exercise_library/domain/entities/custom_exercise_guide.dart';

/// Persists user-created exercise guides across sessions.
class CustomExerciseKeys {
  CustomExerciseKeys._();

  static const String customExercises = 'customExercises';
}

class CustomExerciseStorage {
  CustomExerciseStorage(this._storage);

  final StorageService _storage;

  Future<List<CustomExerciseGuide>> readCustomExerciseGuides() async {
    final raw = await _storage.read(CustomExerciseKeys.customExercises);
    if (raw == null) return const [];
    final list = List<dynamic>.from(raw);
    final guides = <CustomExerciseGuide>[];
    for (final entry in list) {
      try {
        final map = entry as Map<String, dynamic>;
        guides.add(_fromMap(map));
      } catch (_) {
        // Skip corrupt entries.
      }
    }
    return guides;
  }

  Future<void> writeCustomExerciseGuide(CustomExerciseGuide guide) async {
    final existing = await readCustomExerciseGuides();
    final updated = <CustomExerciseGuide>[];
    var replaced = false;
    for (final item in existing) {
      if (item.id == guide.id) {
        updated.add(guide);
        replaced = true;
      } else {
        updated.add(item);
      }
    }
    if (!replaced) updated.add(guide);
    await _storage.write(
      CustomExerciseKeys.customExercises,
      updated.map(_toMap).toList(),
    );
  }

  Future<void> deleteCustomExerciseGuide(String id) async {
    final existing = await readCustomExerciseGuides();
    final remaining = existing.where((g) => g.id != id).toList();
    await _storage.write(CustomExerciseKeys.customExercises, remaining);
  }

  Future<void> clearCustomExerciseGuides() async {
    await _storage.write(CustomExerciseKeys.customExercises, const []);
  }

  Map<String, dynamic> _toMap(CustomExerciseGuide guide) {
    return {
      'id': guide.id,
      'name': guide.name,
      'primaryMuscle': guide.primaryMuscle,
      'secondaryMuscles': guide.secondaryMuscles.toList(),
      'cue': guide.cue,
      'videoId': guide.videoId,
      'createdAt': guide.createdAt.millisecondsSinceEpoch,
    };
  }

  CustomExerciseGuide _fromMap(Map<String, dynamic> map) {
    return CustomExerciseGuide(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      primaryMuscle: map['primaryMuscle'] as String? ?? '',
      secondaryMuscles: (map['secondaryMuscles'] as List<dynamic>?)
              ?.map((m) => m.toString())
              .where((m) => m.isNotEmpty)
              .toList() ??
          const [],
      cue: map['cue'] as String? ?? '',
      videoId: map['videoId'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as int?) ?? 0,
      ),
    );
  }
}
