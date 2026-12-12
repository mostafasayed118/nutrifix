import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

enum ProfileSyncOutcome {
  noSignedInUser,
  noRemoteProfile,
  adoptedRemote,
  localKept,
  staleIgnored,
  failed,
}

/// Result of one profile sync attempt.
///
/// [localUpdatedAt] and [remoteUpdatedAt] are reporting-only: they never feed
/// the decision of which profile copy wins.
class ProfileSyncResult {
  const ProfileSyncResult({
    required this.outcome,
    this.uid,
    this.localUpdatedAt,
    this.remoteUpdatedAt,
    this.reason = '',
  });

  final ProfileSyncOutcome outcome;
  final String? uid;
  final String? localUpdatedAt;
  final String? remoteUpdatedAt;
  final String reason;
}

/// Applies the W7 profile sync rule for the signed-in user.
///
/// Rule (local wins):
/// 1. No local profile and a remote profile exists -> adopt the remote one.
/// 2. A local profile exists -> local wins. Remote values never overwrite it,
///    even when the remote document is newer.
/// 3. Remote absent, offline or failing -> keep the local profile.
///
/// `updatedAt` is report-only metadata and is never an input to this rule.
/// A fetch is bound to the UID it started for; if the signed-in UID changes
/// before the result is applied (logout or another account), the result is
/// ignored.
class ProfileSyncService {
  ProfileSyncService({
    UserProfileRepository? repository,
    Future<Map<String, dynamic>> Function()? readLocal,
    String? Function()? currentUid,
    Future<void> Function(Map<String, dynamic> values)? adoptRemote,
    Future<void> Function(String uid)? pushLocal,
    Duration remoteTimeout = const Duration(seconds: 8),
  })  : _repository = repository ?? UserProfileRepository(),
        _readLocal = readLocal ?? _defaultReadLocal,
        _currentUid = currentUid,
        _adoptRemote = adoptRemote ?? _defaultAdoptRemote,
        _pushLocal = pushLocal,
        _remoteTimeout = remoteTimeout;

  final UserProfileRepository _repository;
  final Future<Map<String, dynamic>> Function() _readLocal;
  final String? Function()? _currentUid;
  final Future<void> Function(Map<String, dynamic> values) _adoptRemote;
  final Future<void> Function(String uid)? _pushLocal;
  final Duration _remoteTimeout;

  static const Set<String> _profileFields = <String>{
    'fullName',
    'phoneNumber',
    'email',
    'country',
    'dateOfBirth',
    'gender',
    'weight',
    'height',
  };

  static Future<Map<String, dynamic>> _defaultReadLocal() async =>
      LocalProfile.read();

  static Future<void> _defaultAdoptRemote(Map<String, dynamic> values) =>
      LocalProfile.save(values);

  String? _signedInUid() => (_currentUid ?? _repository.currentUidOrNull)();

  Future<void> _retryLocalPush(String uid) async {
    if (_signedInUid() != uid) {
      return;
    }
    try {
      await (_pushLocal ?? _repository.pushLocalProfile)(uid)
          .timeout(_remoteTimeout);
    } catch (_) {
      // Retry policy: the local copy stays the user's truth; the next Profile
      // open and the next sign-in try again.
    }
  }

  static bool _hasProfile(Map<String, dynamic> profile) {
    for (final key in _profileFields) {
      if ((profile[key]?.toString().trim() ?? '').isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  Future<ProfileSyncResult> sync() async {
    final uid = _signedInUid();
    if (uid == null || uid.isEmpty) {
      return const ProfileSyncResult(
        outcome: ProfileSyncOutcome.noSignedInUser,
        reason: 'No signed-in user; nothing fetched.',
      );
    }

    // 2a: await the local read before judging absence. A local profile that
    // has not finished loading is never treated as absent.
    final local = await _readLocal();
    final localExists = _hasProfile(local);
    final localUpdatedAt = local['updatedAt']?.toString();

    // Retry a push that failed on an earlier save. This runs on every Profile
    // open and every sign-in, using the current local profile.
    if (localExists) {
      await _retryLocalPush(uid);
    }

    final RemoteProfile? remote;
    try {
      remote =
          await _repository.fetchProfileForUid(uid).timeout(_remoteTimeout);
    } catch (error) {
      AppLogger.error('ProfileSyncService.sync fetch', error);
      return ProfileSyncResult(
        outcome: ProfileSyncOutcome.failed,
        uid: uid,
        localUpdatedAt: localUpdatedAt,
        reason: 'Remote fetch failed or timed out; local profile kept.',
      );
    }

    // 2c: a fetch started for one account must never apply after a switch.
    if (_signedInUid() != uid) {
      return ProfileSyncResult(
        outcome: ProfileSyncOutcome.staleIgnored,
        uid: uid,
        localUpdatedAt: localUpdatedAt,
        remoteUpdatedAt: remote?.updatedAt,
        reason: 'Signed-in UID changed while fetching; result ignored.',
      );
    }

    if (remote == null || remote.values.isEmpty) {
      return ProfileSyncResult(
        outcome: ProfileSyncOutcome.noRemoteProfile,
        uid: uid,
        localUpdatedAt: localUpdatedAt,
        remoteUpdatedAt: remote?.updatedAt,
        reason: 'No remote profile; local profile kept.',
      );
    }

    if (localExists) {
      return ProfileSyncResult(
        outcome: ProfileSyncOutcome.localKept,
        uid: uid,
        localUpdatedAt: localUpdatedAt,
        remoteUpdatedAt: remote.updatedAt,
        reason: 'Local profile exists; local wins even if remote is newer.',
      );
    }

    // A local save may have landed while the fetch was in flight. Re-read at
    // apply time so that save still wins.
    final current = await _readLocal();
    if (_hasProfile(current)) {
      return ProfileSyncResult(
        outcome: ProfileSyncOutcome.localKept,
        uid: uid,
        localUpdatedAt: current['updatedAt']?.toString(),
        remoteUpdatedAt: remote.updatedAt,
        reason: 'Local profile appeared during the fetch; local wins.',
      );
    }

    if (_signedInUid() != uid) {
      return ProfileSyncResult(
        outcome: ProfileSyncOutcome.staleIgnored,
        uid: uid,
        localUpdatedAt: localUpdatedAt,
        remoteUpdatedAt: remote.updatedAt,
        reason: 'Signed-in UID changed before apply; result ignored.',
      );
    }

    await _adoptRemote(remote.values);
    return ProfileSyncResult(
      outcome: ProfileSyncOutcome.adoptedRemote,
      uid: uid,
      localUpdatedAt: localUpdatedAt,
      remoteUpdatedAt: remote.updatedAt,
      reason: 'No local profile; remote profile adopted.',
    );
  }
}
