// Phase 3 contract: the WGER repository is offline-first over Drift.
// A fake fetch function stands in for HTTP (no real network in tests):
// successful pages are cached before being returned, and any fetch
// failure falls back to what is already cached.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/content/wger_repository.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';

import '../../support/sqlite_test_setup.dart';

Map<String, dynamic> _pageJson() => <String, dynamic>{
      'count': 2,
      'next':
          'https://wger.de/api/v2/exerciseinfo/?format=json&language=2&status=2&page=2',
      'previous': null,
      'results': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 42,
          'name': 'Squat',
          'description': '<p>King of exercises</p>',
          'category': <String, dynamic>{'id': 10, 'name': 'Legs'},
          'muscles': <Map<String, dynamic>>[
            <String, dynamic>{'id': 13, 'name': 'Quadriceps'},
          ],
          'equipment': <Map<String, dynamic>>[
            <String, dynamic>{'id': 3, 'name': 'Barbell'},
          ],
          'images': <Map<String, dynamic>>[
            <String, dynamic>{
              'image': 'https://example.com/squat.jpg',
              'is_main': true,
            },
          ],
        },
        <String, dynamic>{
          'id': 43,
          'name': 'Bench Press',
          'description': '',
          'category': 2,
          'muscles': <dynamic>[],
          'equipment': <dynamic>[],
          'images': <dynamic>[],
        },
      ],
    };

class _FakeFetch {
  Object? error;
  final List<Uri> calls = <Uri>[];

  Future<Map<String, dynamic>> call(Uri uri) async {
    calls.add(uri);
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    if (uri.path.endsWith('/42/')) {
      return _pageJson()['results'][0] as Map<String, dynamic>;
    }
    return _pageJson();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ensureTestSqlite();

  late AppDatabase database;
  late _FakeFetch fetch;
  late WgerRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    fetch = _FakeFetch();
    repository = WgerRepository(database: database, fetchJson: fetch.call);
  });

  tearDown(() async {
    await database.close();
  });

  test('browse asks WGER with the required params and parses the page',
      () async {
    final result = await repository.browse();

    expect(fetch.calls, hasLength(1));
    final uri = fetch.calls.single;
    expect(uri.scheme, 'https');
    expect(uri.host, 'wger.de');
    expect(uri.path, '/api/v2/exerciseinfo/');
    expect(uri.queryParameters['format'], 'json');
    expect(uri.queryParameters['language'], '2');
    expect(uri.queryParameters['status'], '2');

    expect(result.fromCache, isFalse);
    expect(result.nextUrl, contains('page=2'));
    expect(
        result.exercises.map((e) => e.name), <String>['Squat', 'Bench Press']);

    final squat = result.exercises.first;
    expect(squat.id, 42);
    expect(squat.categoryName, 'Legs');
    expect(squat.muscleNames, <String>['Quadriceps']);
    expect(squat.equipmentNames, <String>['Barbell']);
    expect(squat.imageUrl, 'https://example.com/squat.jpg');
    expect(squat.descriptionText, 'King of exercises');
    expect(result.exercises.last.imageUrl, isNull);
  });

  test('browse passes the search term and a page url through', () async {
    await repository.browse(search: 'squat');
    expect(fetch.calls.last.queryParameters['search'], 'squat');

    const next =
        'https://wger.de/api/v2/exerciseinfo/?format=json&language=2&status=2&page=2';
    await repository.browse(pageUrl: next);
    expect(fetch.calls.last.toString(), next);
  });

  test('fetched exercises are cached in Drift for offline use', () async {
    await repository.browse();

    final cached = await repository.cached(search: 'bench');
    expect(cached.map((e) => e.name), <String>['Bench Press']);
  });

  test('a fetch failure falls back to the cached exercises', () async {
    await repository.browse();
    fetch.error = Exception('no network');

    final result = await repository.browse(search: 'bench');

    expect(result.fromCache, isTrue);
    expect(result.exercises.map((e) => e.name), <String>['Bench Press']);
  });

  test('detail fetches, caches, then serves the cache offline', () async {
    final fetched = await repository.detail(42);
    expect(fetched?.name, 'Squat');
    expect(fetch.calls.last.path, '/api/v2/exerciseinfo/42/');

    fetch.error = Exception('no network');
    final cachedDetail = await repository.detail(42);
    expect(cachedDetail?.name, 'Squat');
  });

  test('corrupted cache rows are skipped, valid ones survive', () async {
    await repository.browse();
    await database.into(database.cachedExercises).insert(
          CachedExercisesCompanion.insert(
            externalId: 999,
            name: 'Broken',
            dataJson: 'not-json{{',
            fetchedAt: DateTime(2026, 12, 11),
          ),
        );

    final cached = await repository.cached();

    expect(
      cached.map((e) => e.name),
      containsAll(<String>['Squat', 'Bench Press']),
    );
    expect(cached.map((e) => e.id), isNot(contains(999)));
    // The raw payload survived the round trip for the detail screen.
    final squat = cached.firstWhere((e) => e.id == 42);
    expect(jsonDecode(squat.rawJson)['id'], 42);
  });
}
