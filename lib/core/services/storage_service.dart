/// Storage key constants used by the exercise library custom-guide layer.
class CustomExerciseKeys {
  CustomExerciseKeys._();

  static const String customExercises = 'customExercises';
}

/// App storage for JSON data and private media files.
abstract class StorageService {
  Stream<Set<String>> get changes;

  Future<void> init();

  Future<dynamic> read(String key);

  Future<void> write(String key, Object? value);

  String resolveMediaPath(String relativePath);

  Future<String> importMedia(String sourcePath, {required bool isVideo});

  Future<void> deleteMedia(String relativePath);

  Future<void> dispose();
}

class StorageServiceWrapper {
  StorageServiceWrapper(this._service);

  final StorageService _service;

  StorageService get storage => _service;
}
