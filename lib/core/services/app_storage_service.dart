import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../constant/app_constants.dart';
import 'storage_service.dart';

/// JSON file storage in the app's private documents folder, plus private media
/// files. No account and no network are needed.
class AppStorageService implements StorageService {
  AppStorageService(this.rootDir);

  final String rootDir;

  static const Uuid _uuid = Uuid();

  final StreamController<Set<String>> _changes =
      StreamController<Set<String>>.broadcast();
  final Map<String, dynamic> _cache = {};
  Future<void> _writeQueue = Future.value();
  bool _initialized = false;

  @override
  Stream<Set<String>> get changes => _changes.stream;

  File get _dataFile => File(p.join(rootDir, AppConstants.dataFileName));

  String get mediaDir => p.join(rootDir, AppConstants.mediaDirName);

  @override
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      if (!await _dataFile.exists()) return;
      final decoded = jsonDecode(await _dataFile.readAsString());
      if (decoded is Map<String, dynamic>) {
        _cache.addAll(decoded);
      } else if (decoded is Map) {
        _cache.addAll(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // A damaged or unreadable file must not stop the app from opening.
      _cache.clear();
    }
  }

  @override
  Future<dynamic> read(String key) async {
    if (!_initialized) await init();
    return _cache[key];
  }

  @override
  Future<void> write(String key, Object? value) async {
    if (!_initialized) await init();
    _cache[key] = value;
    _changes.add({key});

    final payload = jsonEncode({'version': 1, ..._cache});
    final task = _writeQueue.then((_) async {
      await Directory(rootDir).create(recursive: true);
      await _dataFile.writeAsString(payload, flush: true);
    });
    _writeQueue = task.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return task;
  }

  @override
  String resolveMediaPath(String relativePath) => p.join(rootDir, relativePath);

  @override
  Future<String> importMedia(String sourcePath, {required bool isVideo}) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const FileSystemException(
        'The selected file is no longer available.',
      );
    }
    var extension = p.extension(sourcePath).replaceFirst('.', '').toLowerCase();
    const imageExtensions = {
      'jpg',
      'jpeg',
      'png',
      'webp',
      'gif',
      'bmp',
      'heic',
      'heif',
    };
    const videoExtensions = {'mp4', 'm4v', 'mov', 'webm', 'mkv', '3gp', 'avi'};
    final allowed = isVideo ? videoExtensions : imageExtensions;
    if (!allowed.contains(extension)) {
      extension = isVideo ? 'mp4' : 'jpg';
    }
    final directory = Directory(mediaDir);
    await directory.create(recursive: true);
    final fileName = '${_uuid.v4()}.$extension';
    final target = File(p.join(mediaDir, fileName));
    await source.copy(target.path);
    return '${AppConstants.mediaDirName}/$fileName';
  }

  @override
  Future<void> deleteMedia(String relativePath) async {
    if (!relativePath.startsWith('${AppConstants.mediaDirName}/') ||
        relativePath.contains('..')) {
      return;
    }
    final file = File(resolveMediaPath(relativePath));
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Leaving an unused file behind is harmless.
    }
  }

  @override
  Future<void> dispose() async {
    await _writeQueue;
    await _changes.close();
  }
}
