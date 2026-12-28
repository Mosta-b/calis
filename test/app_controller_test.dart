import 'dart:convert';
import 'dart:io';

import 'package:calis/core/config/app_dependencies.dart';
import 'package:calis/core/services/app_storage_service.dart';
import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/workouts/data/data_source/ready_workouts_data.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('calis_controller_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Workout customWorkout({
    String id = 'custom-1',
    String? coverFile,
    String? videoFile,
  }) {
    final ready = kReadyWorkouts.first;
    return Workout(
      id: id,
      title: 'My own plan',
      summary: 'A plan I built.',
      level: WorkoutLevel.intermediate,
      exercises: List.of(ready.exercises),
      isCustom: true,
      coverAsset: coverFile == null ? ready.coverAsset : null,
      coverFile: coverFile,
      videoAsset: videoFile == null ? ready.videoAsset : null,
      videoFile: videoFile,
      createdAt: DateTime(2026, 12, 20),
    );
  }

  test('custom workout and sessions survive a restart', () async {
    final deps = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );

    await deps.workoutsBloc.saveCustom(customWorkout());
    await deps.progressBloc.addWorkoutSession(
      WorkoutSession(
        id: 's1',
        workoutId: 'custom-1',
        workoutTitle: 'My own plan',
        level: WorkoutLevel.intermediate,
        completedAt: DateTime(2026, 12, 28, 9),
        durationSeconds: 1500,
        completedSets: 19,
        totalSets: 19,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(deps.workoutsBloc.byId('custom-1'), isNotNull);
    expect(deps.workoutsBloc.byId('custom-1')!.isCustom, isTrue);
    expect(deps.progressBloc.state.sessions, hasLength(1));
    await deps.dispose();

    final reloaded = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final customWorkouts = reloaded.workoutsBloc.state.workouts
        .where((w) => w.isCustom)
        .toList();
    expect(customWorkouts, hasLength(1));
    expect(customWorkouts.first.title, 'My own plan');
    expect(customWorkouts.first.coverAsset, isNotNull);
    expect(reloaded.progressBloc.state.sessions, hasLength(1));
    expect(reloaded.progressBloc.state.sessions.first.durationSeconds, 1500);
    expect(reloaded.workoutsBloc.byId('ready-first-steps'), isNotNull);
    await reloaded.dispose();
  });

  test(
    'same-day body check-in replaces the earlier one and persists',
    () async {
      final deps = await AppDependencies.create(
        storage: AppStorageService(tempDir.path),
      );

      await deps.bodyTrackerBloc.saveMetric(
        BodyMetric(
          id: 'first',
          date: DateTime(2026, 12, 28),
          weightKg: 80,
          bodyFatPercent: 20,
        ),
      );
      await deps.bodyTrackerBloc.saveMetric(
        BodyMetric(
          id: 'second',
          date: DateTime(2026, 12, 28, 20),
          weightKg: 79.4,
          bodyFatPercent: 19.6,
        ),
      );
      await deps.bodyTrackerBloc.saveMetric(
        BodyMetric(id: 'older', date: DateTime(2026, 12, 20), weightKg: 80.5),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = deps.bodyTrackerBloc.state;
      expect(state.metrics, hasLength(2));
      expect(state.metricOn(DateTime(2026, 12, 28))!.weightKg, 79.4);
      expect(state.metricOn(DateTime(2026, 12, 21)), isNull);
      expect(state.metrics.first.date, DateTime(2026, 12, 28));
      await deps.dispose();

      final onDisk = jsonDecode(
        await File('${tempDir.path}/calis_data.json').readAsString(),
      ) as Map<String, dynamic>;
      expect(onDisk['bodyMetrics'], hasLength(2));

      final reloaded = await AppDependencies.create(
        storage: AppStorageService(tempDir.path),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final reloadedState = reloaded.bodyTrackerBloc.state;
      expect(reloadedState.metrics, hasLength(2));
      expect(
        reloadedState.metricOn(DateTime(2026, 12, 28))!.bodyFatPercent,
        19.6,
      );
      expect(reloadedState.metricOn(DateTime(2026, 12, 20))!.weightKg, 80.5);
      expect(reloadedState.metricOn(DateTime(2026, 12, 20))!.hasFat, isFalse);
      await reloaded.dispose();
    },
  );

  test('deleting a custom workout removes its private media', () async {
    final deps = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );

    final mediaDir = Directory('${tempDir.path}/media');
    await mediaDir.create(recursive: true);
    final cover = File('${mediaDir.path}/cover.jpg');
    final video = File('${mediaDir.path}/demo.mp4');
    await cover.writeAsBytes([1, 2, 3]);
    await video.writeAsBytes([4, 5, 6]);

    await deps.workoutsBloc.saveCustom(
      customWorkout(
        id: 'custom-media',
        coverFile: 'media/cover.jpg',
        videoFile: 'media/demo.mp4',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(await cover.exists(), isTrue);
    expect(await video.exists(), isTrue);

    await deps.workoutsBloc.deleteCustom('custom-media');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(deps.workoutsBloc.byId('custom-media'), isNull);
    expect(await cover.exists(), isFalse);
    expect(await video.exists(), isFalse);
    await deps.dispose();

    final reloaded = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );
    expect(
      reloaded.workoutsBloc.state.workouts.where((w) => w.isCustom),
      isEmpty,
    );
    await reloaded.dispose();
  });

  test('deleting a check-in removes only that day', () async {
    final deps = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );
    await deps.bodyTrackerBloc.saveMetric(
      BodyMetric(id: 'a', date: DateTime(2026, 12, 27), weightKg: 79),
    );
    await deps.bodyTrackerBloc.saveMetric(
      BodyMetric(id: 'b', date: DateTime(2026, 12, 28), weightKg: 78.6),
    );

    await deps.bodyTrackerBloc.deleteMetric('a');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(deps.bodyTrackerBloc.state.metricOn(DateTime(2026, 12, 27)), isNull);
    expect(
      deps.bodyTrackerBloc.state.metricOn(DateTime(2026, 12, 28))!.weightKg,
      78.6,
    );
    await deps.dispose();

    final reloaded = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(reloaded.bodyTrackerBloc.state.metrics, hasLength(1));
    expect(reloaded.bodyTrackerBloc.state.metrics.first.id, 'b');
    await reloaded.dispose();
  });

  test('settings changes survive a restart', () async {
    final deps = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );
    await deps.settingsBloc.updateSettings(
      deps.settingsBloc.state.settings.copyWith(
        weeklyGoal: 6,
        timerWork: 45,
        timerRest: 20,
        timerRounds: 10,
      ),
    );
    await deps.dispose();

    final reloaded = await AppDependencies.create(
      storage: AppStorageService(tempDir.path),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(reloaded.settingsBloc.state.settings.weeklyGoal, 6);
    expect(reloaded.settingsBloc.state.settings.timerWork, 45);
    expect(reloaded.settingsBloc.state.settings.timerRest, 20);
    expect(reloaded.settingsBloc.state.settings.timerRounds, 10);
    await reloaded.dispose();
  });
}
