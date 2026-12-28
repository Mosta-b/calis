import 'dart:async';

import '../constant/app_constants.dart';
import 'storage_service.dart';

/// Storage that keeps data in memory. Widget tests use this because fake async
/// time cannot finish real disk writes.
class InMemoryStorageService implements StorageService {
  InMemoryStorageService([Map<String, dynamic>? seed]) {
    if (seed != null) _cache.addAll(seed);
  }

  final Map<String, dynamic> _cache = {};
  final StreamController<Set<String>> _changes =
      StreamController<Set<String>>.broadcast();
  int _mediaCounter = 0;

  @override
  Stream<Set<String>> get changes => _changes.stream;

  @override
  Future<void> init() async {}

  @override
  Future<dynamic> read(String key) async => _cache[key];

  @override
  Future<void> write(String key, Object? value) async {
    _cache[key] = value;
    _changes.add({key});
  }

  @override
  String resolveMediaPath(String relativePath) => relativePath;

  @override
  Future<String> importMedia(String sourcePath, {required bool isVideo}) async {
    _mediaCounter++;
    final extension = isVideo ? 'mp4' : 'jpg';
    return '${AppConstants.mediaDirName}/memory-$_mediaCounter.$extension';
  }

  @override
  Future<void> deleteMedia(String relativePath) async {}

  @override
  Future<void> dispose() async {
    await _changes.close();
  }
}
