import 'package:flutter/foundation.dart';

import '../data/app_repository.dart';
import '../data/ready_workouts.dart';
import '../models/app_settings.dart';
import '../models/body_metric.dart';
import '../models/workout.dart';
import '../models/workout_session.dart';

/// Single source of truth for plans, history and preferences.
class AppController extends ChangeNotifier {
  AppController(this.repository, {List<Workout>? readyWorkouts})
    : _readyWorkouts = readyWorkouts ?? kReadyWorkouts;

  final AppRepository repository;
  final List<Workout> _readyWorkouts;

  final List<Workout> _customWorkouts = [];
  final List<WorkoutSession> _sessions = [];
  final List<BodyMetric> _bodyMetrics = [];
  AppSettings _settings = const AppSettings();

  bool _loaded = false;
  Future<void> _writeQueue = Future.value();

  bool get isLoaded => _loaded;
  AppSettings get settings => _settings;
  List<Workout> get readyWorkouts => List.unmodifiable(_readyWorkouts);
  List<Workout> get customWorkouts => List.unmodifiable(_customWorkouts);

  /// Ready plans first, then personal plans (newest first).
  List<Workout> get allWorkouts => [..._readyWorkouts, ..._customWorkouts];

  /// Most recent first.
  List<WorkoutSession> get sessions => List.unmodifiable(_sessions);

  /// Body check-ins, newest date first. One entry per calendar day.
  List<BodyMetric> get bodyMetrics => List.unmodifiable(_bodyMetrics);

  Future<void> init() async {
    final data = await repository.load();
    _customWorkouts
      ..clear()
      ..addAll(data.customWorkouts);
    _sessions
      ..clear()
      ..addAll(data.sessions)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    _bodyMetrics
      ..clear()
      ..addAll(data.bodyMetrics)
      ..sort((a, b) => b.date.compareTo(a.date));
    _settings = data.settings;
    _loaded = true;
    notifyListeners();
  }

  Workout? byId(String id) {
    for (final workout in allWorkouts) {
      if (workout.id == id) return workout;
    }
    return null;
  }

  Future<void> saveCustom(Workout workout) async {
    final index = _customWorkouts.indexWhere((item) => item.id == workout.id);
    if (index == -1) {
      _customWorkouts.insert(0, workout);
    } else {
      _customWorkouts[index] = workout;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteCustom(String workoutId) async {
    final index = _customWorkouts.indexWhere((item) => item.id == workoutId);
    if (index == -1) return;
    final removed = _customWorkouts.removeAt(index);
    await _persist();
    await cleanupMediaIfUnused(removed.coverFile);
    await cleanupMediaIfUnused(removed.videoFile);
    notifyListeners();
  }

  Future<void> addSession(WorkoutSession session) async {
    _sessions.insert(0, session);
    _sessions.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    await _persist();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    await _persist();
    notifyListeners();
  }

  /// The check-in for a calendar day, if one exists.
  BodyMetric? metricOn(DateTime day) {
    for (final metric in _bodyMetrics) {
      if (metric.isOn(day)) return metric;
    }
    return null;
  }

  /// Add a check-in. A second entry on the same day replaces the first.
  Future<void> saveMetric(BodyMetric metric) async {
    _bodyMetrics.removeWhere(
      (item) => item.id == metric.id || item.isOn(metric.date),
    );
    _bodyMetrics.add(metric);
    _bodyMetrics.sort((a, b) => b.date.compareTo(a.date));
    await _persist();
    notifyListeners();
  }

  Future<void> deleteMetric(String id) async {
    final before = _bodyMetrics.length;
    _bodyMetrics.removeWhere((item) => item.id == id);
    if (_bodyMetrics.length == before) return;
    await _persist();
    notifyListeners();
  }

  Future<String> importMedia(String sourcePath, {required bool isVideo}) {
    return repository.importMedia(sourcePath, isVideo: isVideo);
  }

  /// Delete a private media file if no personal workout still uses it.
  Future<void> cleanupMediaIfUnused(String? relativePath) async {
    if (relativePath == null) return;
    final stillUsed = _customWorkouts.any(
      (workout) =>
          workout.coverFile == relativePath ||
          workout.videoFile == relativePath,
    );
    if (!stillUsed) await repository.deleteMedia(relativePath);
  }

  Future<void> _persist() {
    final snapshot = AppData(
      customWorkouts: List.of(_customWorkouts),
      sessions: List.of(_sessions),
      settings: _settings,
      bodyMetrics: List.of(_bodyMetrics),
    );
    final task = _writeQueue.then((_) => repository.save(snapshot));
    _writeQueue = task.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return task;
  }
}
