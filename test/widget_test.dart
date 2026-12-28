import 'package:calis/app.dart';
import 'package:calis/data/app_repository.dart';
import 'package:calis/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// No real file I/O inside a widget test: FakeAsync cannot finish disk writes.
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
  // Pump fixed frames instead of pumpAndSettle: a blinking text cursor or a
  // looping indicator can keep requesting frames for a long time.
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('tabs open and a body check-in can be logged and charted', (
    WidgetTester tester,
  ) async {
    final controller = AppController(_MemoryRepository());
    await controller.init();

    await tester.pumpWidget(CalisApp(controller: controller));
    await _settle(tester);

    // Today tab. Scroll down to the next-session card and start button.
    expect(find.text('CALIS'), findsOneWidget);
    expect(find.text('Show up.\nGet stronger.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Start next session'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await _settle(tester);
    expect(find.text('Start next session'), findsOneWidget);
    expect(find.text('First Steps'), findsWidgets);

    // Workout library.
    await tester.tap(find.text('Workouts'));
    await _settle(tester);
    expect(find.text('Find your\nnext move.'), findsOneWidget);
    expect(find.text('New workout'), findsOneWidget);
    expect(find.text('First Steps'), findsOneWidget);

    // Interval timer.
    await tester.tap(find.text('Timer'));
    await _settle(tester);
    expect(find.text('Start timer'), findsOneWidget);
    expect(find.text('Push. Rest.\nRepeat.'), findsOneWidget);

    // Training progress.
    await tester.tap(find.text('Progress'));
    await _settle(tester);
    expect(find.text('Your progress'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Weekly goal'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Weekly goal'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Recent sessions'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent sessions'), findsOneWidget);

    // Body tracker.
    await tester.tap(find.text('Body'));
    await _settle(tester);
    expect(find.text('Body tracker'), findsOneWidget);
    expect(find.text("Log today's check-in"), findsOneWidget);

    // Log weight and body fat for today.
    await tester.tap(find.text("Log today's check-in"));
    await _settle(tester);
    expect(find.text('Log check-in'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '78.4');
    await tester.enterText(find.byType(TextField).at(1), '18.2');
    await tester.tap(find.text('Save check-in'));
    await _settle(tester);

    expect(find.text("Update today's check-in"), findsOneWidget);
    expect(find.text('78.4'), findsWidgets);
    expect(find.text('18.2'), findsWidgets);
    expect(controller.bodyMetrics, hasLength(1));
    expect(controller.bodyMetrics.first.weightKg, 78.4);
    expect(controller.bodyMetrics.first.bodyFatPercent, 18.2);

    // Scroll down to the calendar and the saved history row.
    await tester.scrollUntilVisible(
      find.text('Calendar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Calendar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Weight 78.4 kg · Today'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Weight 78.4 kg · Today'), findsOneWidget);
    expect(find.text('Body fat 18.2%'), findsOneWidget);

    // Training view now shows the quick body card with the latest weight.
    await tester.tap(find.text('Training'));
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.textContaining('Latest: 78.4 kg'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Latest: 78.4 kg'), findsOneWidget);
  });
}
