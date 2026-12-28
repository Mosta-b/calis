import 'package:calis/data/app_repository.dart';
import 'package:calis/models/workout.dart';
import 'package:calis/screens/workouts/active_workout_screen.dart';
import 'package:calis/state/app_controller.dart';
import 'package:calis/theme/app_theme.dart';
import 'package:calis/utils/feedback.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class _MemoryRepository extends AppRepository {
  _MemoryRepository() : super('memory');

  AppData _data = AppData.empty();

  @override
  Future<AppData> load() async => _data;

  @override
  Future<void> save(AppData data) async {
    _data = data;
  }
}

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
    final controller = AppController(_MemoryRepository());
    await controller.init();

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
      ChangeNotifierProvider<AppController>.value(
        value: controller,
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

    expect(find.text('Session complete.'), findsOneWidget);
    expect(find.text('Saved to your progress'), findsOneWidget);
    expect(controller.sessions, hasLength(1));
    expect(controller.sessions.first.workoutTitle, 'Quick Test');
    expect(controller.sessions.first.completedSets, 3);
    expect(controller.sessions.first.totalSets, 3);
    expect(controller.sessions.first.isComplete, isTrue);

    await tester.tap(find.text('Done'));
    await _settle(tester);
    expect(find.text('Quick Test'), findsNothing);
  });
}
