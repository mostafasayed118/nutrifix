import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// The two local plan sets one sync pass moves as a unit.
typedef PlansData = ({
  List<Map<String, dynamic>> mealPlans,
  List<Map<String, dynamic>> workoutPlans,
});

/// Reads the remote plans document for [uid] (null when absent).
typedef PlanRemoteReader = Future<Map<String, dynamic>?> Function(String uid);

/// Writes the remote plans document for [uid].
typedef PlanRemoteWriter = Future<void> Function(
  String uid,
  Map<String, dynamic> doc,
);

/// Reads the current local plan sets.
typedef PlansLocalReader = Future<PlansData> Function();

/// Persists plan sets locally: [PlanSyncService.persistLocal] replaces
/// the local stores (remote adopted), [PlanSyncService.mirrorLocal]
/// only mirrors them into the Drift cache (local pushed).
typedef PlansLocalWriter = Future<void> Function(PlansData data);

enum PlanSyncOutcome {
  noSignedInUser,
  offline,
  noRemotePlans,
  adoptedRemote,
  localPushed,
  staleIgnored,
  failed,
}

/// Result of one plan sync attempt. The outcomes are reporting-only;
/// the local-wins decision never depends on timestamps.
class PlanSyncResult {
  const PlanSyncResult({
    required this.outcome,
    this.uid,
    this.reason = '',
  });

  final PlanSyncOutcome outcome;
  final String? uid;
  final String reason;
}

/// Syncs the workout/meal plan sets to Firestore
/// `users/{uid}/plans/current` under the same local-wins rule as the
/// profile (W7):
///
/// 1. A non-empty local set always wins: it is pushed over the remote
///    copy and mirrored into the Drift cache. The remote copy is read
///    first so a fetch failure aborts the push instead of overwriting
///    blindly, but its contents never replace local plans.
/// 2. An empty local set adopts the remote plans when they exist.
/// 3. No signed-in user, no network, any failure, or an account switch
///    mid-flight: local data is kept untouched and nothing throws.
///
/// Local storage stays the source of truth offline; the remote copy is
/// only a backup/restore channel. [readLocal]/[persistLocal]/
/// [mirrorLocal] are required so the production wiring (AppStorage
/// plan stores + Drift mirror) is explicit at the call site.
class PlanSyncService {
  PlanSyncService({
    UserProfileRepository? repository,
    PlanRemoteReader? readRemote,
    PlanRemoteWriter? writeRemote,
    required PlansLocalReader readLocal,
    required PlansLocalWriter persistLocal,
    required PlansLocalWriter mirrorLocal,
    String? Function()? currentUid,
    Future<bool> Function()? isOnline,
    Duration remoteTimeout = const Duration(seconds: 8),
  })  : _repository = repository ?? UserProfileRepository(),
        _readRemote = readRemote ?? _defaultReadRemote,
        _writeRemote = writeRemote ?? _defaultWriteRemote,
        _readLocal = readLocal,
        _persistLocal = persistLocal,
        _mirrorLocal = mirrorLocal,
        _currentUid = currentUid,
        _isOnline = isOnline ?? _defaultIsOnline,
        _remoteTimeout = remoteTimeout;

  final UserProfileRepository _repository;
  final PlanRemoteReader _readRemote;
  final PlanRemoteWriter _writeRemote;
  final PlansLocalReader _readLocal;
  final PlansLocalWriter _persistLocal;
  final PlansLocalWriter _mirrorLocal;
  final String? Function()? _currentUid;
  final Future<bool> Function() _isOnline;
  final Duration _remoteTimeout;

  static Future<Map<String, dynamic>?> _defaultReadRemote(String uid) async {
    if (LocalAuth.enabled) {
      return null;
    }
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('plans')
        .doc('current')
        .get();
    return snapshot.data();
  }

  static Future<void> _defaultWriteRemote(
    String uid,
    Map<String, dynamic> doc,
  ) async {
    if (LocalAuth.enabled) {
      return;
    }
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('plans')
        .doc('current')
        .set(
      <String, dynamic>{
        ...doc,
        'uid': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Reachability probe without a connectivity dependency: a DNS
  /// lookup that resolves within a few seconds counts as online.
  /// Anything else (including a throwing probe) is offline.
  static Future<bool> _defaultIsOnline() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  String? _signedInUid() => (_currentUid ?? _repository.currentUidOrNull)();

  static List<Map<String, dynamic>> _planList(Object? value, String label) {
    if (value == null) {
      return const <Map<String, dynamic>>[];
    }
    if (value is! List) {
      AppLogger.error(
        'PlanSyncService.remotePlans',
        'Discarding corrupted $label container (${value.runtimeType}).',
      );
      return const <Map<String, dynamic>>[];
    }
    final plans = <Map<String, dynamic>>[];
    for (final entry in value) {
      if (entry is Map) {
        plans.add(Map<String, dynamic>.from(entry));
      } else {
        AppLogger.error(
          'PlanSyncService.remotePlans',
          'Skipping malformed $label entry (${entry.runtimeType}).',
        );
      }
    }
    return plans;
  }

  static PlansData _plansFromRemote(Map<String, dynamic>? doc) {
    if (doc == null) {
      return (
        mealPlans: const <Map<String, dynamic>>[],
        workoutPlans: const <Map<String, dynamic>>[],
      );
    }
    return (
      mealPlans: _planList(doc['mealPlans'], 'mealPlans'),
      workoutPlans: _planList(doc['workoutPlans'], 'workoutPlans'),
    );
  }

  Future<PlanSyncResult> syncPlans() async {
    final uid = _signedInUid();
    if (uid == null || uid.isEmpty) {
      return const PlanSyncResult(
        outcome: PlanSyncOutcome.noSignedInUser,
        reason: 'No signed-in user; nothing fetched.',
      );
    }

    bool online;
    try {
      online = await _isOnline();
    } catch (_) {
      online = false;
    }
    if (!online) {
      return PlanSyncResult(
        outcome: PlanSyncOutcome.offline,
        uid: uid,
        reason: 'Device is offline; local plans kept.',
      );
    }

    // Read the remote copy first: a fetch failure aborts the sync so a
    // blind push can never overwrite it unseen.
    final Map<String, dynamic>? remoteDoc;
    try {
      remoteDoc = await _readRemote(uid).timeout(_remoteTimeout);
    } catch (error) {
      AppLogger.error('PlanSyncService.syncPlans fetch', error);
      return PlanSyncResult(
        outcome: PlanSyncOutcome.failed,
        uid: uid,
        reason: 'Remote fetch failed or timed out; local plans kept.',
      );
    }

    // A sync started for one account must never apply after a switch.
    if (_signedInUid() != uid) {
      return PlanSyncResult(
        outcome: PlanSyncOutcome.staleIgnored,
        uid: uid,
        reason: 'Signed-in UID changed while fetching; result ignored.',
      );
    }

    // Read local at apply time, so a plan saved during the fetch wins.
    final PlansData local;
    try {
      local = await _readLocal();
    } catch (error) {
      AppLogger.error('PlanSyncService.syncPlans readLocal', error);
      return PlanSyncResult(
        outcome: PlanSyncOutcome.failed,
        uid: uid,
        reason: 'Local plans could not be read; nothing changed.',
      );
    }
    if (_signedInUid() != uid) {
      return PlanSyncResult(
        outcome: PlanSyncOutcome.staleIgnored,
        uid: uid,
        reason: 'Signed-in UID changed before apply; result ignored.',
      );
    }

    final hasLocal =
        local.mealPlans.isNotEmpty || local.workoutPlans.isNotEmpty;
    if (hasLocal) {
      // Local wins: push the whole local set over the remote copy.
      try {
        await _writeRemote(uid, <String, dynamic>{
          'mealPlans': local.mealPlans,
          'workoutPlans': local.workoutPlans,
        }).timeout(_remoteTimeout);
      } catch (error) {
        AppLogger.error('PlanSyncService.syncPlans push', error);
        return PlanSyncResult(
          outcome: PlanSyncOutcome.failed,
          uid: uid,
          reason: 'Remote write failed; local plans kept.',
        );
      }
      // The push landed on the right account's document; mirroring now
      // would write this account's plans into the new account's local
      // stores after a switch, so it is skipped when stale.
      if (_signedInUid() != uid) {
        return PlanSyncResult(
          outcome: PlanSyncOutcome.staleIgnored,
          uid: uid,
          reason: 'Signed-in UID changed after push; mirror skipped.',
        );
      }
      try {
        await _mirrorLocal(local);
      } catch (error) {
        // The remote copy is updated and AppStorage still holds the
        // plans; the next sync re-mirrors into Drift.
        AppLogger.error('PlanSyncService.syncPlans mirror', error);
      }
      return PlanSyncResult(
        outcome: PlanSyncOutcome.localPushed,
        uid: uid,
        reason: 'Local plans exist; local wins and was pushed.',
      );
    }

    final remote = _plansFromRemote(remoteDoc);
    final hasRemote =
        remote.mealPlans.isNotEmpty || remote.workoutPlans.isNotEmpty;
    if (!hasRemote) {
      return PlanSyncResult(
        outcome: PlanSyncOutcome.noRemotePlans,
        uid: uid,
        reason: 'No remote plans; local plans kept.',
      );
    }

    try {
      await _persistLocal(remote);
    } catch (error) {
      AppLogger.error('PlanSyncService.syncPlans adopt', error);
      return PlanSyncResult(
        outcome: PlanSyncOutcome.failed,
        uid: uid,
        reason: 'Adopting remote plans failed; local plans kept.',
      );
    }
    return PlanSyncResult(
      outcome: PlanSyncOutcome.adoptedRemote,
      uid: uid,
      reason: 'No local plans; remote plans adopted.',
    );
  }
}
