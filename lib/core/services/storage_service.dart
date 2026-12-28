/// Low-level private storage used by the feature data sources.
abstract class StorageService {
  /// Emits the keys that changed after each write.
  Stream<Set<String>> get changes;

  Future<void> init();

  Future<dynamic> read(String key);

  Future<void> write(String key, Object? value);

  /// Turn a path saved in JSON ("media/abc.mp4") into an absolute path.
  String resolveMediaPath(String relativePath);

  /// Copy a picked image or video into private storage and return its relative
  /// path so the file keeps working if the gallery file is deleted.
  Future<String> importMedia(String sourcePath, {required bool isVideo});

  Future<void> deleteMedia(String relativePath);

  Future<void> dispose();
}
