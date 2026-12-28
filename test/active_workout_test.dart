import 'package:calis/core/config/app_dependencies.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/services/app_feedback_service.dart';
import 'package:calis/core/services/in_memory_storage_service.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/active_workout_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() => AppFeedback.enabled = false);
  tearDown(() => AppFeedback.enabled = true);

  testWidgets('zero-rest sets advance and a timed set finishes the session', (
    WidgetTester tester,
  ) async {
    final dependencies = await AppDependencies.create(
      storage: InMemoryStorageService(),
    );
    addTearDown(dependencies.dispose);

    final workout = Workout(
      id: 'quick-test',
      title: 'Quick Test',
      summary: 'Two fast exercises for a flow test.',
      level: WorkoutLevel.beginner,
      isCustom: true,
      coverAsset: 'assets/images/workouts/first_steps.jpg',
      videoAsset: 'assets/videos/first_steps.mp4',
      createdAt: DateTime(2026, 1, 1),
      exercises: const [
        Exercise(
          id: 'quick-1',
          name: 'Push-Up',
          kind: ExerciseKind.reps,
          sets: 2,
          reps: 3,
          restSeconds: 0,
        ),
        Exercise(
          id: 'quick-2',
          name: 'Plank',
          kind: ExerciseKind.timed,
          sets: 1,
          seconds: 2,
          restSeconds: 0,
        ),
      ],
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ProgressBloc>.value(value: dependencies.progressBloc),
          BlocProvider<ExerciseLibraryBloc>.value(
            value: dependencies.exerciseLibraryBloc,
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ActiveWorkoutScreen(workout: workout),
        ),
      ),
    );
    await _settle(tester);

    // Ready screen.
    expect(find.text('Quick Test'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
    await tester.tap(find.text('Start workout'));
    await _settle(tester);

    // First rep set.
    expect(find.text('Push-Up'), findsOneWidget);
    expect(find.text('SET 1 OF 2'), findsOneWidget);
    await tester.tap(find.text('Set done'));
    await _settle(tester);

    // Zero rest must move straight to the second set of the same movement.
    expect(find.text('Push-Up'), findsOneWidget);
    expect(find.text('SET 2 OF 2'), findsOneWidget);

    await tester.tap(find.text('Set done'));
    await _settle(tester);

    // Next exercise is timed, so it shows a countdown.
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('SECONDS LEFT'), findsOneWidget);
    expect(find.text('Finish set'), findsOneWidget);

    // Let real time pass so the 2-second countdown can reach zero.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2300)),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await _settle(tester);

    final sessions = dependencies.progressBloc.state.sessions;
    expect(find.text('Session complete.'), findsOneWidget);
    expect(find.text('Saved to your progress'), findsOneWidget);
    expect(sessions, hasLength(1));
    expect(sessions.first.workoutTitle, 'Quick Test');
    expect(sessions.first.completedSets, 3);
    expect(sessions.first.totalSets, 3);
    expect(sessions.first.isComplete, isTrue);

    await tester.tap(find.text('Done'));
    await _settle(tester);
    expect(find.text('Quick Test'), findsNothing);
  });
}
