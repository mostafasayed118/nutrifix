/// The single key/value seam over the app's local storage.
///
/// [AppStorage] is the only implementation. The namespaced half ([read],
/// [write], [writeInMemory], [remove], [erase], [getKeys]) is the JSON store
/// the app features use: keys are prefixed and values are JSON-encoded.
///
/// The raw half ([getRaw], [setRaw], [containsRaw], [removeRaw]) addresses
/// entries that predate the namespaced store (medicine reminders, the
/// onboarding flag) and must keep their exact keys and stored formats; moving
/// an entry between the halves needs a data migration, not just a code change.
abstract class Storage {
  bool get isReady;

  /// Resolves the backing store. Safe to call more than once.
  Future<bool> ensureReady();

  T? read<T>(String key);

  Future<void> write(String key, Object? value);

  void writeInMemory(String key, Object? value);

  Future<void> remove(String key);

  Future<void> erase();

  Iterable<String> getKeys();

  /// Reads a raw entry. Synchronous on purpose: it sees the values resolved by
  /// [ensureReady] and returns null before it completes, like the cache helper
  /// it replaces.
  Object? getRaw(String key);

  /// Writes a raw entry, preserving the platform's native value types.
  Future<bool> setRaw(String key, Object? value);

  Future<bool> containsRaw(String key);

  /// Removes a raw entry. Named apart from [remove], which only touches the
  /// namespaced store.
  Future<bool> removeRaw(String key);
}
