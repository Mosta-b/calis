import 'dart:convert';
import 'dart:io';

import 'package:calis/data/exercise_library.dart';
import 'package:calis/data/ready_workouts.dart';
import 'package:calis/models/app_settings.dart';
import 'package:calis/models/body_metric.dart';
import 'package:calis/models/workout.dart';
import 'package:calis/models/workout_session.dart';
import 'package:calis/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every ready plan has a unique bundled picture and video', () {
    expect(kReadyWorkouts.length, 6);
    expect(
      kReadyWorkouts.where((workout) => workout.level == WorkoutLevel.beginner),
      hasLength(2),
    );
    expect(
      kReadyWorkouts.where(
        (workout) => workout.level == WorkoutLevel.intermediate,
      ),
      hasLength(2),
    );
    expect(
      kReadyWorkouts.where((workout) => workout.level == WorkoutLevel.advanced),
      hasLength(2),
    );

    final covers = <String>{};
    final videos = <String>{};
    final ids = <String>{};
    for (final workout in kReadyWorkouts) {
      expect(workout.isCustom, isFalse);
      expect(workout.exercises, isNotEmpty);
      expect(workout.coverAsset, isNotNull);
      expect(workout.videoAsset, isNotNull);
      expect(
        File(workout.coverAsset!).existsSync(),
        isTrue,
        reason: '${workout.title} cover is missing',
      );
      expect(
        File(workout.videoAsset!).existsSync(),
        isTrue,
        reason: '${workout.title} video is missing',
      );
      expect(
        covers.add(workout.coverAsset!),
        isTrue,
        reason: '${workout.title} reuses a cover',
      );
      expect(
        videos.add(workout.videoAsset!),
        isTrue,
        reason: '${workout.title} reuses a video',
      );
      expect(ids.add(workout.id), isTrue);
      for (final exercise in workout.exercises) {
        final guide = ExerciseLibrary.guideFor(exercise);
        expect(
          guide,
          isNotNull,
          reason: '${exercise.name} has no library guide',
        );
        expect(
          exercise.libraryId,
          isNotNull,
          reason: '${exercise.name} has no library id',
        );
        expect(guide!.primaryMuscles, isNotEmpty);
        expect(guide.videoId, isNotEmpty);
        expect(guide.videoSeconds, greaterThan(0));
      }
    }
    expect(File('assets/sounds/beep.wav').existsSync(), isTrue);
  });

  test('exercise library gives every move muscles and real media', () {
    expect(ExerciseLibrary.all.length, 40);
    final ids = <String>{};
    final videos = <String>{};
    for (final guide in ExerciseLibrary.all) {
      expect(ids.add(guide.id), isTrue, reason: 'duplicate ${guide.id}');
      expect(
        videos.add(guide.videoId),
        isTrue,
        reason: '${guide.name} reuses a video',
      );
      expect(guide.name, isNotEmpty);
      expect(guide.primaryMuscles, isNotEmpty);
      expect(guide.cues, isNotEmpty);
      expect(guide.equipment, isNotEmpty);
      expect(guide.videoTitle, isNotEmpty);
      expect(guide.videoAuthor, isNotEmpty);
      expect(guide.videoSeconds, greaterThan(0));
      expect(Uri.tryParse(guide.thumbnailUrl)?.host, 'i.ytimg.com');
      expect(guide.thumbnailUrl, contains(guide.videoId));
    }

    for (final filter in kMuscleFilters) {
      final results = ExerciseLibrary.search(filterId: filter.id);
      expect(results, isNotEmpty, reason: 'empty filter ${filter.id}');
      if (filter.id != 'all') {
        for (final guide in results) {
          expect(guide.hasMuscle(filter.id), isTrue);
        }
      }
    }

    expect(
      ExerciseLibrary.search(query: 'pull up').map((guide) => guide.id),
      contains('pull-up'),
    );
    expect(
      ExerciseLibrary.search(query: 'inverted row').map((guide) => guide.id),
      contains('australian-row'),
    );
    expect(ExerciseLibrary.search(query: 'abcxyz'), isEmpty);
    expect(ExerciseLibrary.byName('Hollow Body Hold')?.id, 'hollow-hold');
    expect(
      ExerciseLibrary.guideFor(
        const Exercise(
          id: 'legacy',
          name: 'L-Sit',
          kind: ExerciseKind.timed,
          sets: 3,
          seconds: 20,
          restSeconds: 60,
        ),
      )?.id,
      'l-sit',
    );
  });

  test('workout and exercise JSON round-trip', () {
    final workout = Workout(
      id: 'custom-1',
      title: 'My bar session',
      summary: 'Short and hard.',
      level: WorkoutLevel.advanced,
      isCustom: true,
      coverAsset: null,
      coverFile: 'media/cover.jpg',
      videoAsset: null,
      videoFile: 'media/demo.mp4',
      createdAt: DateTime(2026, 12, 20, 10, 30),
      exercises: const [
        Exercise(
          id: 'e1',
          libraryId: 'pull-up',
          name: 'Pull-Up',
          kind: ExerciseKind.reps,
          sets: 4,
          reps: 6,
          restSeconds: 90,
          cue: 'Chin over the bar.',
        ),
        Exercise(
          id: 'e2',
          name: 'L-Sit',
          kind: ExerciseKind.timed,
          sets: 3,
          seconds: 20,
          restSeconds: 60,
        ),
      ],
    );

    final restored = Workout.fromJson(
      jsonDecode(jsonEncode(workout.toJson())) as Map<String, dynamic>,
    );
    expect(restored.id, workout.id);
    expect(restored.title, workout.title);
    expect(restored.level, WorkoutLevel.advanced);
    expect(restored.isCustom, isTrue);
    expect(restored.coverFile, 'media/cover.jpg');
    expect(restored.videoFile, 'media/demo.mp4');
    expect(restored.coverAsset, isNull);
    expect(restored.exercises, hasLength(2));
    expect(restored.exercises.first.kind, ExerciseKind.reps);
    expect(restored.exercises.first.libraryId, 'pull-up');
    expect(restored.exercises.last.libraryId, isNull);
    expect(restored.exercises.first.prescription, '4 × 6 reps');
    expect(restored.exercises.last.prescription, '3 × 00:20');
    expect(restored.totalSets, 7);
    expect(restored.estimatedMinutes, greaterThan(1));
  });

  test('body metric JSON round-trip and day matching', () {
    final metric = BodyMetric(
      id: 'm1',
      date: DateTime(2026, 12, 27, 18, 45),
      weightKg: 78.4,
      bodyFatPercent: 18.2,
    );
    expect(metric.date, DateTime(2026, 12, 27));
    expect(metric.isOn(DateTime(2026, 12, 27, 1)), isTrue);
    expect(metric.isOn(DateTime(2026, 12, 28)), isFalse);

    final restored = BodyMetric.fromJson(
      jsonDecode(jsonEncode(metric.toJson())) as Map<String, dynamic>,
    );
    expect(restored.id, 'm1');
    expect(restored.date, DateTime(2026, 12, 27));
    expect(restored.weightKg, 78.4);
    expect(restored.bodyFatPercent, 18.2);

    final weightOnly = BodyMetric(
      id: 'm2',
      date: DateTime(2026, 12, 26),
      weightKg: 79,
    );
    expect(weightOnly.hasWeight, isTrue);
    expect(weightOnly.hasFat, isFalse);
    final restoredEmpty = BodyMetric.fromJson(
      jsonDecode(jsonEncode(weightOnly.toJson())),
    );
    expect(restoredEmpty.bodyFatPercent, isNull);
    expect(restoredEmpty.weightKg, 79);
  });

  test('settings JSON clamps unsafe values and keeps defaults', () {
    expect(AppSettings.fromJson(const {}).weeklyGoal, 4);
    final parsed = AppSettings.fromJson(const {
      'weeklyGoal': 99,
      'timerWork': 1,
      'timerRest': -5,
      'timerRounds': 0,
    });
    expect(parsed.weeklyGoal, 14);
    expect(parsed.timerWork, 5);
    expect(parsed.timerRest, 0);
    expect(parsed.timerRounds, 1);
  });

  test('session JSON round-trip', () {
    final session = WorkoutSession(
      id: 's1',
      workoutId: 'ready-first-steps',
      workoutTitle: 'First Steps',
      level: WorkoutLevel.beginner,
      completedAt: DateTime(2026, 12, 28, 7, 15),
      durationSeconds: 1234,
      completedSets: 8,
      totalSets: 15,
    );
    final restored = WorkoutSession.fromJson(
      jsonDecode(jsonEncode(session.toJson())) as Map<String, dynamic>,
    );
    expect(restored.id, session.id);
    expect(restored.completedAt, session.completedAt);
    expect(restored.completedSets, 8);
    expect(restored.totalSets, 15);
    expect(restored.isComplete, isFalse);
    expect(restored.completionRate, closeTo(8 / 15, 0.0001));
  });

  test('formatters are stable', () {
    expect(formatClock(75), '01:15');
    expect(formatClock(0), '00:00');
    expect(formatClock(3725), '62:05');
    expect(formatDurationLabel(45), '45s');
    expect(formatDurationLabel(125), '2m 5s');
    expect(formatTotalTime(5400), '1h 30m');
    expect(formatMetricNumber(78.0), '78');
    expect(formatMetricNumber(78.45), '78.5');
    expect(formatSignedMetric(1.2, unit: 'kg'), '+1.2 kg');
    expect(formatSignedMetric(-0.8, unit: 'kg'), '-0.8 kg');
    expect(formatSignedMetric(-0.04, unit: 'kg'), '0 kg');
    expect(formatMonthYear(DateTime(2026, 12, 27)), 'December 2026');
    expect(formatMonthShort(DateTime(2026, 12, 27)), 'Dec');
    expect(formatMonthDay(DateTime(2026, 12, 27)), 'Dec 27');
  });
}
