// Phase 3 gate (v): the CC-BY-SA credits screen must be shown before
// any WGER data. The widgets run against an in-memory fake repository
// (no network, and no Drift isolate: widget tests run in a fake-async
// zone where background-isolate replies never land). The repository
// itself is covered against real Drift in wger_repository_test.dart.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/content/wger_models.dart';
import 'package:nutrifix/core/content/wger_repository.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/credits_screen.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/exercise_browser_view.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/exercise_detail_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

Map<String, dynamic> _exerciseJson({
  required int id,
  required String name,
  String image = '',
}) =>
    <String, dynamic>{
      'id': id,
      'name': name,
      'description': '<p>$name description</p>',
      'category': <String, dynamic>{'id': 10, 'name': 'Legs'},
      'muscles': <dynamic>[],
      'equipment': <dynamic>[],
      'images': image.isEmpty
          ? <dynamic>[]
          : <Map<String, dynamic>>[
              <String, dynamic>{'image': image, 'is_main': true},
            ],
    };

/// In-memory stand-in: records every search and filters the canned
/// exercises by name, mirroring the repository contract the UI uses.
class _FakeWgerRepository extends WgerRepository {
  _FakeWgerRepository(this.database)
      : super(
          database: database,
          fetchJson: (_) async => <String, dynamic>{},
        );

  /// Held only to satisfy the superclass constructor; never queried
  /// (every method the UI uses is overridden), closed in tearDown.
  final AppDatabase database;

  final List<String> searches = <String>[];

  List<WgerExercise> get _canned => <WgerExercise>[
        WgerExercise.fromJson(
          _exerciseJson(
            id: 42,
            name: 'Squat',
            image: 'https://example.com/s.jpg',
          ),
        ),
        WgerExercise.fromJson(_exerciseJson(id: 43, name: 'Bench Press')),
      ];

  @override
  Future<WgerPageResult> browse({String search = '', String? pageUrl}) async {
    searches.add(search);
    final needle = search.trim().toLowerCase();
    final items = _canned
        .where(
          (e) => needle.isEmpty || e.name.toLowerCase().contains(needle),
        )
        .toList();
    return WgerPageResult(exercises: items, nextUrl: null, fromCache: false);
  }
}

/// Bounded settling: pumpAndSettle can hang on the loading indicator
/// and network-image retries, so these tests advance a fixed number of
/// frames instead.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeWgerRepository repository;

  setUpAll(() async {
    await initIsolatedAppStorage('wger_browser');
  });

  setUp(() async {
    await AppStorage().erase();
    repository = _FakeWgerRepository(AppDatabase(NativeDatabase.memory()));
    addTearDown(repository.database.close);
  });

  testWidgets('credits gate blocks WGER data until accepted', (tester) async {
    await tester.pumpApp(
      keyedApp(home: const CreditsScreen(gate: true)),
      overrides: [wgerRepositoryProvider.overrideWithValue(repository)],
    );
    await _settle(tester);

    expect(find.textContaining('CC-BY-SA'), findsOneWidget);
    expect(find.text('Exercise Library'), findsNothing);
    expect(find.text('Squat'), findsNothing);
    expect(AppStorage().read<bool>(wgerCreditsKey) ?? false, isFalse);

    await tester.tap(find.text('Continue'));
    await _settle(tester);
    await _settle(tester);

    expect(AppStorage().read<bool>(wgerCreditsKey), isTrue);
    expect(find.text('Exercise Library'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('search is debounced and filters the list', (tester) async {
    await tester.pumpApp(
      keyedApp(home: const ExerciseBrowserView()),
      overrides: [wgerRepositoryProvider.overrideWithValue(repository)],
    );
    await _settle(tester);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(repository.searches, <String>['']);

    await tester.enterText(find.byType(TextField), 'squat');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repository.searches, <String>['']);

    await tester.pump(const Duration(milliseconds: 500));
    await _settle(tester);
    expect(repository.searches, <String>['', 'squat']);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Bench Press'), findsNothing);
  });

  testWidgets('detail shows a placeholder when the exercise has no image',
      (tester) async {
    final exercise = WgerExercise.fromJson(
      _exerciseJson(id: 43, name: 'Bench Press'),
    );

    await tester.pumpApp(
      keyedApp(home: ExerciseDetailView(exercise: exercise)),
    );
    await _settle(tester);

    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
    expect(find.text('No image available'), findsOneWidget);
    expect(find.textContaining('Bench Press description'), findsOneWidget);
  });

  testWidgets('detail falls back to the placeholder when the image fails',
      (tester) async {
    final exercise = WgerExercise.fromJson(
      _exerciseJson(id: 42, name: 'Squat', image: 'https://example.com/x.jpg'),
    );

    await tester.pumpApp(
      keyedApp(home: ExerciseDetailView(exercise: exercise)),
    );
    await _settle(tester);
    await _settle(tester);

    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
  });
}
