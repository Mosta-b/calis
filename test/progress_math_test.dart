import 'package:calis/core/helpers/progress_math.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/workouts/data/data_source/ready_workouts_data.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:flutter_test/flutter_test.dart';

WorkoutSession _session({
  required String id,
  required WorkoutLevel level,
  required DateTime at,
  String workoutId = 'workout',
}) {
  return WorkoutSession(
    id: id,
    workoutId: workoutId,
    workoutTitle: 'Test workout',
    level: level,
    completedAt: at,
    durationSeconds: 600,
    completedSets: 9,
    totalSets: 9,
  );
}

void main() {
  final monday = DateTime(2026, 12, 28, 12);

  group('path stages', () {
    test('starts at beginner and recommends the first beginner plan', () {
      expect(ProgressMath.stageIndexFor(const []), 0);
      expect(ProgressMath.stageDoneFor(const []), 0);
      expect(ProgressMath.stageTargetFor(0), 3);
      final next = ProgressMath.recommendedWorkout(kReadyWorkouts, const []);
      expect(next.level, WorkoutLevel.beginner);
      expect(next.id, 'ready-first-steps');
    });

    test('three beginner sessions move the path to intermediate', () {
      final sessions = [
        for (var i = 0; i < 2; i++)
          _session(
            id: 'b$i',
            level: WorkoutLevel.beginner,
            at: monday.subtract(Duration(days: i)),
          ),
      ];
      expect(ProgressMath.stageIndexFor(sessions), 0);
      expect(ProgressMath.stageDoneFor(sessions), 2);
      expect(ProgressMath.stageLevelFor(sessions), WorkoutLevel.beginner);

      sessions.add(
        _session(
          id: 'b2',
          level: WorkoutLevel.beginner,
          at: monday.subtract(const Duration(days: 3)),
        ),
      );
      expect(ProgressMath.stageIndexFor(sessions), 1);
      expect(ProgressMath.stageDoneFor(sessions), 0);
      expect(ProgressMath.stageTargetFor(1), 3);
      expect(
        ProgressMath.recommendedWorkout(kReadyWorkouts, sessions).level,
        WorkoutLevel.intermediate,
      );
    });

    test('three intermediate sessions move the path to advanced', () {
      final sessions = [
        for (var i = 0; i < 3; i++)
          _session(
            id: 'b$i',
            level: WorkoutLevel.beginner,
            at: monday.subtract(Duration(days: i)),
          ),
        for (var i = 0; i < 3; i++)
          _session(
            id: 'i$i',
            level: WorkoutLevel.intermediate,
            at: monday.subtract(Duration(days: 4 + i)),
          ),
      ];
      expect(ProgressMath.stageIndexFor(sessions), 2);
      expect(ProgressMath.stageLevelFor(sessions), WorkoutLevel.advanced);
      expect(ProgressMath.stageTargetFor(2), 0);
      expect(
        ProgressMath.recommendedWorkout(kReadyWorkouts, sessions).level,
        WorkoutLevel.advanced,
      );
    });

    test('advanced sessions keep counting after the last stage', () {
      final sessions = [
        for (var i = 0; i < 3; i++)
          _session(
            id: 'b$i',
            level: WorkoutLevel.beginner,
            at: monday.subtract(Duration(days: i)),
          ),
        for (var i = 0; i < 3; i++)
          _session(
            id: 'i$i',
            level: WorkoutLevel.intermediate,
            at: monday.subtract(Duration(days: 4 + i)),
          ),
        _session(id: 'a0', level: WorkoutLevel.advanced, at: monday),
      ];
      expect(ProgressMath.stageIndexFor(sessions), 2);
      expect(ProgressMath.stageDoneFor(sessions), 1);
    });
  });

  group('recommended workout', () {
    test('picks the least completed plan in the current level', () {
      final intermediateIds = kReadyWorkouts
          .where((workout) => workout.level == WorkoutLevel.intermediate)
          .map((workout) => workout.id)
          .toList();
      expect(intermediateIds.length, greaterThanOrEqualTo(2));

      final sessions = [
        for (var i = 0; i < 3; i++)
          _session(
            id: 'b$i',
            level: WorkoutLevel.beginner,
            at: monday.subtract(Duration(days: i)),
          ),
        _session(
          id: 'i0',
          level: WorkoutLevel.intermediate,
          at: monday,
          workoutId: intermediateIds.first,
        ),
      ];
      final next = ProgressMath.recommendedWorkout(kReadyWorkouts, sessions);
      expect(next.level, WorkoutLevel.intermediate);
      expect(next.id, intermediateIds[1]);
    });

    test('cycles back to the first plan when both are done once', () {
      final intermediateIds = kReadyWorkouts
          .where((workout) => workout.level == WorkoutLevel.intermediate)
          .map((workout) => workout.id)
          .toList();
      final sessions = [
        for (var i = 0; i < 3; i++)
          _session(
            id: 'b$i',
            level: WorkoutLevel.beginner,
            at: monday.subtract(Duration(days: i)),
          ),
        _session(
          id: 'i0',
          level: WorkoutLevel.intermediate,
          at: monday,
          workoutId: intermediateIds.first,
        ),
        _session(
          id: 'i1',
          level: WorkoutLevel.intermediate,
          at: monday.subtract(const Duration(days: 1)),
          workoutId: intermediateIds[1],
        ),
      ];
      final next = ProgressMath.recommendedWorkout(kReadyWorkouts, sessions);
      expect(next.id, intermediateIds.first);
    });
  });

  group('time and streak helpers', () {
    test('week starts on Monday', () {
      final days = ProgressMath.weekDays(monday);
      expect(days.first, DateTime(2026, 12, 28));
      expect(days.last, DateTime(2027, 1, 3));
      expect(days.first.weekday, DateTime.monday);
    });

    test('weekly count keeps only sessions in this Monday-Sunday week', () {
      final sessions = [
        _session(
          id: 'last-week',
          level: WorkoutLevel.beginner,
          at: DateTime(2026, 12, 27, 23, 59),
        ),
        _session(
          id: 'monday',
          level: WorkoutLevel.beginner,
          at: DateTime(2026, 12, 28, 0, 1),
        ),
        _session(
          id: 'sunday',
          level: WorkoutLevel.beginner,
          at: DateTime(2027, 1, 3, 23, 59),
        ),
        _session(
          id: 'next-week',
          level: WorkoutLevel.beginner,
          at: DateTime(2027, 1, 4, 0, 1),
        ),
      ];
      expect(ProgressMath.weeklyCount(sessions, now: monday), 2);
    });

    test('streak counts today and consecutive earlier days', () {
      final sessions = [
        _session(id: 'today', level: WorkoutLevel.beginner, at: monday),
        _session(
          id: 'yesterday',
          level: WorkoutLevel.beginner,
          at: monday.subtract(const Duration(days: 1)),
        ),
        _session(
          id: 'two-days',
          level: WorkoutLevel.beginner,
          at: monday.subtract(const Duration(days: 2)),
        ),
      ];
      expect(ProgressMath.currentStreak(sessions, now: monday), 3);
    });

    test('streak survives until the end of a rest day', () {
      final sessions = [
        _session(
          id: 'yesterday',
          level: WorkoutLevel.beginner,
          at: monday.subtract(const Duration(days: 1)),
        ),
        _session(
          id: 'two-days',
          level: WorkoutLevel.beginner,
          at: monday.subtract(const Duration(days: 2)),
        ),
      ];
      expect(ProgressMath.currentStreak(sessions, now: monday), 2);
    });

    test('streak breaks after a full missed day', () {
      final sessions = [
        _session(
          id: 'two-days',
          level: WorkoutLevel.beginner,
          at: monday.subtract(const Duration(days: 2)),
        ),
      ];
      expect(ProgressMath.currentStreak(sessions, now: monday), 0);
    });

    test('multiple sessions on one day count once for the streak', () {
      final sessions = [
        _session(id: 'a', level: WorkoutLevel.beginner, at: monday),
        _session(
          id: 'b',
          level: WorkoutLevel.beginner,
          at: monday.add(const Duration(hours: 2)),
        ),
      ];
      expect(ProgressMath.currentStreak(sessions, now: monday), 1);
    });
  });
}
