import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/widget/workout_row.dart';

import '../support/pump_app.dart';

final WorkoutScheduleEntry _squats = WorkoutScheduleEntry(
  id: 1,
  date: DateTime(2026, 1, 1),
  hour: 8,
  minute: 0,
  title: 'Squats',
  done: true,
  caloriesKcal: 120,
  durationMinutes: 10,
);
const String _squatsImage = 'assets/images/Workout_1.png';

void main() {
  testWidgets('renders the workout name, calories and duration', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: WorkoutRow(entry: _squats, image: _squatsImage),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));

    expect(tester.takeException(), isNull);
    expect(find.text('Squats'), findsOneWidget);
    expect(
      find.text(
        '120 kCal | '
        '${l10n.workoutRowDurationMinutes('10')}',
      ),
      findsOneWidget,
    );
  });
}
