import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// History cap for the entry stores that accumulate one row per scheduled
/// item (meal, workout and sleep schedules). Generous on purpose: it exists
/// to stop unbounded growth of the persisted JSON list, not as a
/// user-facing limit.
const int kSnapshotHistoryLimit = 1000;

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
    this.maxEntries,
  }) : assert(maxEntries == null || maxEntries > 0);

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

  /// Optional retention cap. When set, [add] prunes the oldest entries after
  /// the list grows past this many; reads never prune.
  final int? maxEntries;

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
      if (stored != null && stored is! List) {
        // Unified corrupted-container policy (P34): discard the corrupt
        // container, log it, and start empty.
        AppLogger.error(
          '$storeName.load container',
          'Discarding corrupted container under $storageKey '
              '(${stored.runtimeType}); starting empty.',
        );
      }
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
    final generation = _generation;
    await load();
    if (generation != _generation) {
      return;
    }
    // Strict collision rule (owner decision, P30): a duplicate id is
    // rejected loudly instead of being appended or overwriting. The
    // check runs before any mutation, so the existing entry and the
    // persisted list stay untouched.
    final id = idOf(entry);
    if (_entries.any((item) => idOf(item) == id)) {
      throw StateError('$storeName.add: duplicate id $id already exists.');
    }
    final snapshot = List<T>.of(_entries);
    final previousNextId = _nextId;
    _entries.add(entry);
    if (id >= _nextId) {
      _nextId = id + 1;
    }
    _pruneToCap();
    if (trackRevision) {
      _revision++;
    }
    await _persistOrRollback(snapshot, previousNextId, generation);
  }

  /// Drops the oldest entries (the front of the insertion-ordered list) once
  /// the optional [maxEntries] cap is exceeded. Only [add] calls this, and its
  /// rollback snapshot still holds the pruned entries if the persist fails.
  void _pruneToCap() {
    final cap = maxEntries;
    if (cap == null || _entries.length <= cap) {
      return;
    }
    _entries.removeRange(0, _entries.length - cap);
  }

  Future<void> update(T entry) async {
    final generation = _generation;
    await load();
    if (generation != _generation) {
      return;
    }
    final index = _entries.indexWhere((item) => idOf(item) == idOf(entry));
    if (index == -1) {
      // Strict collision rule (owner decision, P30): updating a missing
      // id fails loudly instead of silently doing nothing. No upsert.
      throw StateError(
        '$storeName.update: no entry with id ${idOf(entry)} exists.',
      );
    }
    final snapshot = List<T>.of(_entries);
    final previousNextId = _nextId;
    _entries[index] = entry;
    if (trackRevision) {
      _revision++;
    }
    await _persistOrRollback(snapshot, previousNextId, generation);
  }

  Future<void> remove(int id) async {
    final generation = _generation;
    await load();
    if (generation != _generation) {
      return;
    }
    final snapshot = List<T>.of(_entries);
    final previousNextId = _nextId;
    _entries.removeWhere((entry) => idOf(entry) == id);
    if (trackRevision) {
      _revision++;
    }
    await _persistOrRollback(snapshot, previousNextId, generation);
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
    int generation,
  ) async {
    try {
      await _persist();
    } catch (error) {
      // A clear (logout) during the write owns the store now: restoring the
      // pre-mutation snapshot would resurrect the previous account's rows.
      if (generation == _generation) {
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
      }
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
