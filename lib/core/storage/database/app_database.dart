import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Exercises fetched from the content API (Phase 3), cached locally so
/// the browser is offline-first. The payload is kept verbatim as JSON;
/// the typed columns are the query surface.
class CachedExercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The WGER exercise id.
  IntColumn get externalId => integer().unique()();

  TextColumn get name => text()();

  TextColumn get dataJson => text()();

  DateTimeColumn get fetchedAt => dateTime()();
}

/// Foods fetched from Open Food Facts or USDA (Phase 4), cached locally
/// the same way as exercises.
class CachedFoods extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `off` or `usda`.
  TextColumn get source => text()();

  /// Barcode for OFF, FDC id for USDA; null for search-only entries.
  TextColumn get externalId => text().nullable()();

  TextColumn get name => text()();

  TextColumn get dataJson => text()();

  DateTimeColumn get fetchedAt => dateTime()();
}

/// One JSON entry of a user-data store (plans, water history, medicines,
/// manual health entries, the local-auth session and its users). The
/// store key is the AppStorage key the data had before the migration,
/// so the legacy shape is recoverable entry by entry. Entry keys are
/// zero-padded sequence strings where order matters, which keeps the
/// lexical order equal to the insertion order.
class UserEntries extends Table {
  TextColumn get storeKey => text()();

  TextColumn get entryKey => text()();

  TextColumn get dataJson => text()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {storeKey, entryKey};
}

/// One-time local markers, currently the legacy-migration flag.
class MetaEntries extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The app's local SQLite cache (Phase 2). Schema v1 is the skeletal
/// set: cached exercises, cached foods, user entries, and meta.
@DriftDatabase(
  tables: [
    CachedExercises,
    CachedFoods,
    UserEntries,
    MetaEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The on-device database file `nutrifix.sqlite` in the application
  /// documents directory, opened lazily by the native driver
  /// (`sqlite3_flutter_libs`, the recommended Flutter driver).
  ///
  /// The foreground executor (not `createInBackground`) is deliberate:
  /// the read-switch facades await this database from synchronous-read
  /// call sites, and a background isolate never replies inside
  /// FakeAsync widget tests (the Phase 3 hang). The local data sets
  /// are small (plans, health entries, cached exercises), so queries
  /// on the UI isolate stay cheap.
  factory AppDatabase.forApp() => AppDatabase(
        LazyDatabase(() async {
          final dir = await getApplicationDocumentsDirectory();
          final file =
              File('${dir.path}${Platform.pathSeparator}nutrifix.sqlite');
          return NativeDatabase(file);
        }),
      );

  @override
  int get schemaVersion => 1;
}
