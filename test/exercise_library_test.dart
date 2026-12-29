import 'package:calis/core/config/app.dart';
import 'package:calis/core/config/app_dependencies.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/services/in_memory_storage_service.dart';
import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/exercise_library/exercise_library_initializer.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_event.dart';
import 'package:calis/src/exercise_library/presentation/widgets/pages/exercise_library_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('library searches, filters by muscle, and returns a choice', (
    WidgetTester tester,
  ) async {
    final bloc = ExerciseLibraryInitializer().createBloc()
      ..add(const ExerciseLibraryRequested());
    addTearDown(bloc.close);

    ExerciseGuide? picked;
    await tester.pumpWidget(
      BlocProvider<ExerciseLibraryBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    picked = await Navigator.of(context).push<ExerciseGuide>(
                      MaterialPageRoute<ExerciseGuide>(
                        builder: (_) => const ExerciseLibraryScreen(),
                      ),
                    );
                  },
                  child: const Text('Open library'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('Open library'));
    await _settle(tester);
    expect(find.text('Exercise library'), findsOneWidget);
    expect(find.textContaining('40 moves'), findsOneWidget);
    expect(find.text('Incline Push-Up'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('exercise-search')), 'pull up');
    await _settle(tester);
    expect(find.text('Pull-Up'), findsOneWidget);
    expect(find.text('Push-Up'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await _settle(tester);
    await tester.tap(find.text('Core'));
    await _settle(tester);
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Push-Up'), findsNothing);
    expect(find.textContaining('moves · real pictures'), findsOneWidget);

    await tester.tap(find.text('Plank'));
    await _settle(tester);
    expect(picked, isNotNull);
    expect(picked!.id, 'plank');
    expect(picked!.primaryMuscles, ['Abs']);
    expect(picked!.videoId, isNotEmpty);
  });

  testWidgets(
    'custom workout adds a library move and saves without own media',
    (WidgetTester tester) async {
      final storage = InMemoryStorageService();
      final dependencies = await AppDependencies.create(
        storage: storage,
      );
      addTearDown(dependencies.dispose);

      await tester.pumpWidget(CalisApp(dependencies: dependencies));
      await _settle(tester);

      await tester.tap(find.text('Workouts'));
      await _settle(tester);
      await tester.tap(find.text('New workout'));
      await _settle(tester);
      expect(find.text('Create workout'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('add-from-library')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await _settle(tester);
      await tester.tap(find.byKey(const Key('add-from-library')));
      await _settle(tester);

      expect(find.text('Exercise library'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('exercise-search')),
        'push-up',
      );
      await _settle(tester);
      await tester.tap(find.text('Push-Up'));
      await _settle(tester);

      // Configure sheet shows the real picture preview and muscle targets.
      expect(find.text('Add exercise'), findsOneWidget);
      expect(find.text('Picture, muscles & video'), findsOneWidget);
      expect(find.text('Chest'), findsOneWidget);
      expect(find.text('Add to workout'), findsOneWidget);

      await tester.ensureVisible(find.text('Add to workout'));
      await _settle(tester);
      await tester.tap(find.text('Add to workout'));
      await _settle(tester);

      expect(find.text('Push-Up'), findsOneWidget);
      expect(find.text('Chest'), findsOneWidget);

      // Scroll back to the top and give the workout a name.
      await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'Quick Push');
      await _settle(tester);

      await tester.tap(find.text('Save to My plans'));
      await _settle(tester);

      final customWorkouts = dependencies.workoutsBloc.state.workouts
          .where((w) => w.isCustom)
          .toList();
      expect(customWorkouts, hasLength(1));
      final saved = customWorkouts.single;
      expect(saved.title, 'Quick Push');
      expect(saved.exercises, hasLength(1));
      expect(saved.exercises.single.libraryId, 'push-up');
      expect(saved.exercises.single.name, 'Push-Up');
      expect(saved.coverAsset, isNull);
      expect(saved.coverFile, isNull);
      expect(saved.videoAsset, isNull);
      expect(saved.videoFile, isNull);
    },
  );
}
