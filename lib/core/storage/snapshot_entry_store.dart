import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Shared engine behind the static snapshot/rollback entry stores
/// (workout schedule, meal schedule, sleep alarms, progress photos).
///
/// Each of those stores owns a list of entries under one storage key,
/// loads it lazily with a generation guard (a load started before logout
/// cannot commit the previous account's rows), and applies mutations
/// optimistically: on a failed persist the pre-mutation snapshot is
/// restored in memory and in the [AppStorage] container map, and the error
/// is rethrown to the caller. This class owns that machinery once; the
/// stores are thin static façades supplying their key, entry type
/// conversions, and any queries.
///
/// [trackRevision] mirrors the one store (workout schedule) whose callers
/// observe a mutation counter; the flag keeps its bump-on-success and
/// bump-on-rollback semantics exact without changing the others.
class SnapshotEntryStore<T> {
  SnapshotEntryStore({
    required this.storageKey,
    required this.storeName,
    required this.idOf,
    required this.fromJson,
    required this.toJson,
    this.trackRevision = false,
  });

  /// The `AppStorage` key the entries persist under.
  final String storageKey;

  /// Logger tag prefix, matching the owning store's class name.
  final String storeName;

  /// Extracts an entry's stable id (drives next-id and update/remove).
  final int Function(T entry) idOf;

  /// Decodes one stored entry. Throwing entries are skipped at load.
  final T Function(Map<String, dynamic> json) fromJson;

  /// Encodes one entry for persistence.
  final Map<String, dynamic> Function(T entry) toJson;

  /// Whether [revision] is bumped on load, mutation, rollback, and clear.
  final bool trackRevision;

  /// Test seam for simulating storage write failures. Unannotated here
  /// because the static façades are the public surface and carry the
  /// `@visibleForTesting` restriction on their forwarding accessors.
  Future<void> Function(String key, Object value)? writeOverride;

  final List<T> _entries = <T>[];
  bool _loaded = false;
  Future<void>? _loading;
  int _nextId = 1;
  int _revision = 0;

  /// Bumped by [clear] so a load that started before a logout cannot commit
  /// the previous account's rows into the emptied store.
  int _generation = 0;

  List<T> get entries => List<T>.unmodifiable(_entries);

  int get nextId => _nextId;

  int get revision => _revision;

  Future<void> load() {
    if (_loaded) {
      return Future<void>.value();
    }
    return _loading ??= _doLoad();
  }

  Future<void> _doLoad() async {
    final generation = _generation;
    try {
      await AppStorage.init();
      if (generation != _generation) {
        return;
      }
      final stored = AppStorage().read(storageKey);
      if (stored is List) {
        final parsed = <T>[];
        for (final item in stored) {
          if (item is! Map) {
            continue;
          }
          try {
            parsed.add(fromJson(Map<String, dynamic>.from(item)));
          } catch (error) {
            AppLogger.error('$storeName.load item', error);
          }
        }
        _entries
          ..clear()
          ..addAll(parsed);
      }
      _loaded = true;
    } catch (error) {
      AppLogger.error('$storeName.load', error);
    } finally {
      if (generation == _generation) {
        _loading = null;
        _refreshNextId();
        if (trackRevision) {
          _revision++;
        }
      }
    }
  }

  Future<void> add(T entry) async {
    await load();
    final snapshot = List<T>.of(_entries);
    final previousNextId = _nextId;
    _entries.add(entry);
    final id = idOf(entry);
    if (id >= _nextId) {
      _nextId = id + 1;
    }
    if (trackRevision) {
      _revision++;
    }
    await _persistOrRollback(snapshot, previousNextId);
  }

  Future<void> update(T entry) async {
    await load();
    final index = _entries.indexWhere((item) => idOf(item) == idOf(entry));
    if (index == -1) {
      return;
    }
    final snapshot = List<T>.of(_entries);
    final previousNextId = _nextId;
    _entries[index] = entry;
    if (trackRevision) {
      _revision++;
    }
    await _persistOrRollback(snapshot, previousNextId);
  }

  Future<void> remove(int id) async {
    await load();
    final snapshot = List<T>.of(_entries);
    final previousNextId = _nextId;
    _entries.removeWhere((entry) => idOf(entry) == id);
    if (trackRevision) {
      _revision++;
    }
    await _persistOrRollback(snapshot, previousNextId);
  }

  void clear() {
    _generation++;
    _entries.clear();
    _loaded = false;
    _loading = null;
    _nextId = 1;
    if (trackRevision) {
      _revision++;
    }
  }

  void resetForTest() {
    clear();
    writeOverride = null;
  }

  Future<void> _persistOrRollback(
    List<T> snapshot,
    int previousNextId,
  ) async {
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      if (trackRevision) {
        _revision++;
      }
      // `write` already put the failed payload in the container map.
      AppStorage().writeInMemory(
        storageKey,
        snapshot.map(toJson).toList(),
      );
      rethrow;
    }
  }

  void _refreshNextId() {
    var highest = 0;
    for (final entry in _entries) {
      final id = idOf(entry);
      if (id > highest) {
        highest = id;
      }
    }
    _nextId = highest + 1;
  }

  Future<void> _persist() async {
    final payload = _entries.map(toJson).toList();
    final override = writeOverride;
    try {
      if (override != null) {
        await override(storageKey, payload);
        return;
      }
      await AppStorage().write(storageKey, payload);
    } catch (error) {
      AppLogger.error('$storeName._persist', error);
      rethrow;
    }
  }
}
