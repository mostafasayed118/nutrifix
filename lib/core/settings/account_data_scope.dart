import 'package:flutter/foundation.dart';

/// One feature's declaration of what belongs to the signed-in account.
///
/// A scope is registered by the feature that owns the data, so `core` never
/// needs to know which presentation folders exist.
@immutable
class AccountDataScope {
  const AccountDataScope({
    required this.name,
    required this.storageKeys,
    this.clearMemory,
  });

  /// Used in failure reports, so it must name the feature, not a key.
  final String name;

  /// `GetStorage` keys owned exclusively by this scope.
  final Set<String> storageKeys;

  /// Drops the in-memory copy held by a live controller, when one exists.
  final Future<void> Function()? clearMemory;
}

/// The single list of account-scoped data, filled at startup.
class AccountDataRegistry {
  AccountDataRegistry._();

  static final List<AccountDataScope> _scopes = <AccountDataScope>[];

  static List<AccountDataScope> get scopes =>
      List<AccountDataScope>.unmodifiable(_scopes);

  static Iterable<String> get storageKeys =>
      _scopes.expand((scope) => scope.storageKeys);

  /// Registers [scopes] atomically.
  ///
  /// A storage key claimed by two scopes means one of them would silently
  /// skip clearing it, so the whole batch is rejected instead.
  static void registerAll(Iterable<AccountDataScope> scopes) {
    final incoming = List<AccountDataScope>.of(scopes);
    final claimed = <String>{...storageKeys};
    for (final scope in incoming) {
      for (final key in scope.storageKeys) {
        if (!claimed.add(key)) {
          throw StateError(
            'Storage key "$key" is claimed by more than one account data '
            'scope.',
          );
        }
      }
    }
    _scopes.addAll(incoming);
  }

  @visibleForTesting
  static void resetForTest() => _scopes.clear();
}
