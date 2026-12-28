import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../models/app_settings.dart';
import '../models/body_metric.dart';
import '../models/workout.dart';
import '../models/workout_session.dart';

class AppData {
  const AppData({
    required this.customWorkouts,
    required this.sessions,
    required this.settings,
    this.bodyMetrics = const [],
  });

  final List<Workout> customWorkouts;
  final List<WorkoutSession> sessions;
  final AppSettings settings;
  final List<BodyMetric> bodyMetrics;

  factory AppData.empty() => const AppData(
    customWorkouts: [],
    sessions: [],
    settings: AppSettings(),
    bodyMetrics: [],
  );
}

/// JSON file storage in the app's private documents folder. No account and no
/// network are needed.
class AppRepository {
  AppRepository(this.rootDir);

  final String rootDir;

  static const String _dataFileName = 'calis_data.json';
  static const Uuid _uuid = Uuid();

  File get _dataFile => File(p.join(rootDir, _dataFileName));
  String get mediaDir => p.join(rootDir, 'media');

  /// Convert a path stored in JSON ("media/abc.mp4") to an absolute path.
  String resolveMediaPath(String relativePath) => p.join(rootDir, relativePath);

  Future<AppData> load() async {
    try {
      if (!await _dataFile.exists()) return AppData.empty();
      final raw = await _dataFile.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return AppData.empty();

      final custom = (decoded['customWorkouts'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Workout.fromJson)
          .toList();
      final sessions =
          (decoded['sessions'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(WorkoutSession.fromJson)
              .toList()
            ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      final settings = AppSettings.fromJson(
        decoded['settings'] as Map<String, dynamic>? ?? const {},
      );
      final bodyMetrics =
          (decoded['bodyMetrics'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(BodyMetric.fromJson)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
      return AppData(
        customWorkouts: custom,
        sessions: sessions,
        settings: settings,
        bodyMetrics: bodyMetrics,
      );
    } catch (_) {
      // A damaged or unreadable file must not stop the app from opening.
      return AppData.empty();
    }
  }

  Future<void> save(AppData data) async {
    await Directory(rootDir).create(recursive: true);
    final payload = jsonEncode({
      'version': 1,
      'customWorkouts': data.customWorkouts
          .map((item) => item.toJson())
          .toList(),
      'sessions': data.sessions.map((item) => item.toJson()).toList(),
      'bodyMetrics': data.bodyMetrics.map((item) => item.toJson()).toList(),
      'settings': data.settings.toJson(),
    });
    await _dataFile.writeAsString(payload, flush: true);
  }

  /// Copy a picked image or video into private storage and return its relative
  /// path so the workout keeps working even if the gallery file is removed.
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
    return 'media/$fileName';
  }

  Future<void> deleteMedia(String relativePath) async {
    if (!relativePath.startsWith('media/') || relativePath.contains('..')) {
      return;
    }
    final file = File(resolveMediaPath(relativePath));
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Leaving an unused file behind is harmless.
    }
  }
}
