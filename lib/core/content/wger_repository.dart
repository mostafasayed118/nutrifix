import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:nutrifix/core/content/wger_client.dart';
import 'package:nutrifix/core/content/wger_models.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// One page of exercise results plus the pagination cursor.
class WgerPageResult {
  const WgerPageResult({
    required this.exercises,
    required this.nextUrl,
    required this.fromCache,
  });

  final List<WgerExercise> exercises;

  /// The API `next` URL verbatim, or null when there is no next page
  /// (always null for cache fallbacks: offline scrolling stops).
  final String? nextUrl;

  /// True when the fetch failed and the page came from Drift instead.
  final bool fromCache;
}

/// Offline-first WGER access (Phase 3).
///
/// Successful fetches are written to the Drift `cachedExercises` table
/// before being returned, so the library keeps working without a
/// connection: any fetch failure falls back to the cached rows. Media
/// is only ever referenced by the API URL, never re-hosted (hard gate
/// vi); the UI shows a placeholder when an image is missing or fails.
class WgerRepository {
  WgerRepository({
    required AppDatabase database,
    required WgerFetchJson fetchJson,
    DateTime Function()? now,
  })  : _database = database,
        _fetchJson = fetchJson,
        _now = now ?? DateTime.now;

  final AppDatabase _database;
  final WgerFetchJson _fetchJson;
  final DateTime Function() _now;

  /// One list page. Without [WgerPageResult.nextUrl] this is the first
  /// page for [search]; with it, the API cursor is followed verbatim.
  Future<WgerPageResult> browse({String search = '', String? pageUrl}) async {
    final uri =
        pageUrl != null ? Uri.parse(pageUrl) : wgerListUri(search: search);
    try {
      final json = await _fetchJson(uri);
      final exercises = <WgerExercise>[];
      final results = json['results'];
      if (results is List) {
        for (final entry in results) {
          if (entry is Map) {
            final exercise =
                WgerExercise.fromJson(Map<String, dynamic>.from(entry));
            await _upsert(exercise);
            exercises.add(exercise);
          }
        }
      }
      final next = json['next'];
      return WgerPageResult(
        exercises: exercises,
        nextUrl: next is String ? next : null,
        fromCache: false,
      );
    } catch (error) {
      AppLogger.error('WgerRepository.browse', error);
      return WgerPageResult(
        exercises: await cached(search: search),
        nextUrl: null,
        fromCache: true,
      );
    }
  }

  /// One exercise by WGER id: fresh fetch first (and cached), cache
  /// when offline, null when the exercise is unknown everywhere.
  Future<WgerExercise?> detail(int id) async {
    try {
      final json = await _fetchJson(wgerDetailUri(id));
      final exercise = WgerExercise.fromJson(json);
      await _upsert(exercise);
      return exercise;
    } catch (error) {
      AppLogger.error('WgerRepository.detail', error);
      final row = await (_database.select(_database.cachedExercises)
            ..where((t) => t.externalId.equals(id)))
          .getSingleOrNull();
      if (row == null) {
        return null;
      }
      return _parseRow(row);
    }
  }

  /// Everything cached so far, name-filtered when [search] is given.
  /// Corrupted cache rows are logged and skipped (P34 policy).
  Future<List<WgerExercise>> cached({String search = ''}) async {
    final rows = await _database.select(_database.cachedExercises).get();
    final needle = search.trim().toLowerCase();
    final exercises = <WgerExercise>[];
    for (final row in rows) {
      final exercise = _parseRow(row);
      if (exercise == null) {
        continue;
      }
      if (needle.isEmpty || exercise.name.toLowerCase().contains(needle)) {
        exercises.add(exercise);
      }
    }
    exercises.sort((a, b) => a.name.compareTo(b.name));
    return exercises;
  }

  WgerExercise? _parseRow(CachedExercise row) {
    try {
      final decoded = jsonDecode(row.dataJson);
      if (decoded is Map) {
        return WgerExercise.fromJson(Map<String, dynamic>.from(decoded));
      }
      throw const FormatException('cached payload is not a JSON object');
    } catch (error) {
      AppLogger.error(
        'WgerRepository.cache',
        'Discarding corrupted cached exercise ${row.externalId}: $error',
      );
      return null;
    }
  }

  Future<void> _upsert(WgerExercise exercise) {
    return _database.into(_database.cachedExercises).insert(
          CachedExercisesCompanion.insert(
            externalId: exercise.id,
            name: exercise.name,
            dataJson: exercise.rawJson,
            fetchedAt: _now(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }
}
