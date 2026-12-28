import 'dart:convert';
import 'dart:io';

import 'package:calis/data/app_repository.dart';
import 'package:calis/data/ready_workouts.dart';
import 'package:calis/models/body_metric.dart';
import 'package:calis/models/workout.dart';
import 'package:calis/models/workout_session.dart';
import 'package:calis/state/app_controller.dart';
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
    final controller = AppController(AppRepository(tempDir.path));
    await controller.init();

    await controller.saveCustom(customWorkout());
    await controller.addSession(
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

    expect(controller.byId('custom-1'), isNotNull);
    expect(controller.byId('custom-1')!.isCustom, isTrue);
    expect(controller.sessions, hasLength(1));

    final reloaded = AppController(AppRepository(tempDir.path));
    await reloaded.init();
    expect(reloaded.customWorkouts, hasLength(1));
    expect(reloaded.customWorkouts.first.title, 'My own plan');
    expect(reloaded.customWorkouts.first.coverAsset, isNotNull);
    expect(reloaded.sessions, hasLength(1));
    expect(reloaded.sessions.first.durationSeconds, 1500);
    expect(reloaded.byId('ready-first-steps'), isNotNull);
  });

  test(
    'same-day body check-in replaces the earlier one and persists',
    () async {
      final controller = AppController(AppRepository(tempDir.path));
      await controller.init();

      await controller.saveMetric(
        BodyMetric(
          id: 'first',
          date: DateTime(2026, 12, 28),
          weightKg: 80,
          bodyFatPercent: 20,
        ),
      );
      await controller.saveMetric(
        BodyMetric(
          id: 'second',
          date: DateTime(2026, 12, 28, 20),
          weightKg: 79.4,
          bodyFatPercent: 19.6,
        ),
      );
      await controller.saveMetric(
        BodyMetric(id: 'older', date: DateTime(2026, 12, 20), weightKg: 80.5),
      );

      expect(controller.bodyMetrics, hasLength(2));
      expect(controller.metricOn(DateTime(2026, 12, 28))!.weightKg, 79.4);
      expect(controller.metricOn(DateTime(2026, 12, 21)), isNull);
      expect(controller.bodyMetrics.first.date, DateTime(2026, 12, 28));

      final onDisk = jsonDecode(
        await File('${tempDir.path}/calis_data.json').readAsString(),
      ) as Map<String, dynamic>;
      expect(onDisk['bodyMetrics'], hasLength(2));

      final reloaded = AppController(AppRepository(tempDir.path));
      await reloaded.init();
      expect(reloaded.bodyMetrics, hasLength(2));
      expect(reloaded.metricOn(DateTime(2026, 12, 28))!.bodyFatPercent, 19.6);
      expect(reloaded.metricOn(DateTime(2026, 12, 20))!.weightKg, 80.5);
      expect(reloaded.metricOn(DateTime(2026, 12, 20))!.hasFat, isFalse);
    },
  );

  test('deleting a custom workout removes its private media', () async {
    final controller = AppController(AppRepository(tempDir.path));
    await controller.init();

    final mediaDir = Directory('${tempDir.path}/media');
    await mediaDir.create(recursive: true);
    final cover = File('${mediaDir.path}/cover.jpg');
    final video = File('${mediaDir.path}/demo.mp4');
    await cover.writeAsBytes([1, 2, 3]);
    await video.writeAsBytes([4, 5, 6]);

    await controller.saveCustom(
      customWorkout(
        id: 'custom-media',
        coverFile: 'media/cover.jpg',
        videoFile: 'media/demo.mp4',
      ),
    );
    expect(await cover.exists(), isTrue);
    expect(await video.exists(), isTrue);

    await controller.deleteCustom('custom-media');
    expect(controller.byId('custom-media'), isNull);
    expect(await cover.exists(), isFalse);
    expect(await video.exists(), isFalse);

    final reloaded = AppController(AppRepository(tempDir.path));
    await reloaded.init();
    expect(reloaded.customWorkouts, isEmpty);
  });

  test('deleting a check-in removes only that day', () async {
    final controller = AppController(AppRepository(tempDir.path));
    await controller.init();
    await controller.saveMetric(
      BodyMetric(id: 'a', date: DateTime(2026, 12, 27), weightKg: 79),
    );
    await controller.saveMetric(
      BodyMetric(id: 'b', date: DateTime(2026, 12, 28), weightKg: 78.6),
    );

    await controller.deleteMetric('a');
    expect(controller.metricOn(DateTime(2026, 12, 27)), isNull);
    expect(controller.metricOn(DateTime(2026, 12, 28))!.weightKg, 78.6);

    final reloaded = AppController(AppRepository(tempDir.path));
    await reloaded.init();
    expect(reloaded.bodyMetrics, hasLength(1));
    expect(reloaded.bodyMetrics.first.id, 'b');
  });

  test('settings changes survive a restart', () async {
    final controller = AppController(AppRepository(tempDir.path));
    await controller.init();
    await controller.updateSettings(
      controller.settings.copyWith(
        weeklyGoal: 6,
        timerWork: 45,
        timerRest: 20,
        timerRounds: 10,
      ),
    );

    final reloaded = AppController(AppRepository(tempDir.path));
    await reloaded.init();
    expect(reloaded.settings.weeklyGoal, 6);
    expect(reloaded.settings.timerWork, 45);
    expect(reloaded.settings.timerRest, 20);
    expect(reloaded.settings.timerRounds, 10);
  });
}
