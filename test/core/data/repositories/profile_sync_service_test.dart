import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/data/repositories/profile_sync_service.dart';
import 'package:fitness_workout_app_1/core/data/repositories/user_profile_repository.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UserProfileRepository repository;
  late String? currentUid;
  late List<String> requestedUids;
  late List<Map<String, dynamic>> adopted;

  setUpAll(() async {
    await initIsolatedGetStorage('profile_sync_service');
  });

  setUp(() async {
    await GetStorage().erase();
    LocalAuth.enabled = false;
    repository = UserProfileRepository();
    currentUid = 'uid-a';
    requestedUids = <String>[];
    adopted = <Map<String, dynamic>>[];
  });

  tearDown(() async {
    UserProfileRepository.resetDocumentReader();
    await GetStorage().erase();
  });

  ProfileSyncService buildSync({
    Future<Map<String, dynamic>> Function()? readLocal,
    Future<void> Function(String uid)? pushLocal,
    Duration timeout = const Duration(milliseconds: 200),
  }) {
    return ProfileSyncService(
      repository: repository,
      readLocal: readLocal ?? () async => LocalProfile.read(),
      currentUid: () => currentUid,
      adoptRemote: (values) async {
        adopted.add(values);
        await LocalProfile.save(values);
      },
      pushLocal: pushLocal ?? (uid) async {},
      remoteTimeout: timeout,
    );
  }

  void setRemote(
    Map<String, dynamic>? users, [
    Map<String, dynamic>? extra,
  ]) {
    UserProfileRepository.readDocument = (collection, uid) async {
      requestedUids.add(uid);
      return collection == 'users' ? users : extra;
    };
  }

  test('adopts the remote profile when no local profile exists', () async {
    final remoteUpdatedAt =
        Timestamp.fromDate(DateTime.utc(2030, 1, 2, 3, 4, 5));
    setRemote(
      <String, dynamic>{
        'fullName': 'Remote Nour',
        'email': 'remote@example.com',
        'updatedAt': remoteUpdatedAt,
      },
      <String, dynamic>{
        'weight': '72',
        'height': '170',
        'gender': 'Female',
        'dateOfBirth': '1996-04-12',
      },
    );

    final result = await buildSync().sync();

    expect(result.outcome, ProfileSyncOutcome.adoptedRemote);
    expect(result.remoteUpdatedAt, '2030-01-02T03:04:05.000Z');
    expect(adopted, hasLength(1));
    expect(adopted.single['fullName'], 'Remote Nour');
    expect(adopted.single['weight'], '72');
    // The server timestamp is never written back into the local profile.
    expect(adopted.single.containsKey('updatedAt'), isFalse);

    final local = LocalProfile.read();
    expect(local['fullName'], 'Remote Nour');
    expect(local['weight'], '72');
    expect(local['gender'], 'Female');
    expect(local.containsKey('updatedAt'), isFalse);
  });

  test('local profile wins even when the remote document is newer', () async {
    await LocalProfile.mergeSaved(
      <String, dynamic>{'weight': '70'},
      now: DateTime.utc(2020, 1, 1),
    );
    setRemote(
      <String, dynamic>{
        'fullName': 'Remote Nour',
        'updatedAt': Timestamp.fromDate(DateTime.utc(2030)),
      },
      <String, dynamic>{'weight': '99'},
    );

    final result = await buildSync().sync();

    expect(result.outcome, ProfileSyncOutcome.localKept);
    expect(result.localUpdatedAt, '2020-01-01T00:00:00.000Z');
    expect(result.remoteUpdatedAt, isNotNull);
    expect(adopted, isEmpty);
    expect(LocalProfile.read()['weight'], '70');
  });

  test('local profile wins when it carries no updatedAt at all', () async {
    await LocalProfile.merge(<String, dynamic>{'weight': '70'});
    setRemote(
      <String, dynamic>{'fullName': 'Remote Nour'},
      <String, dynamic>{
        'weight': '99',
        'updatedAt': Timestamp.fromDate(DateTime.utc(2030)),
      },
    );

    final result = await buildSync().sync();

    expect(result.outcome, ProfileSyncOutcome.localKept);
    expect(result.localUpdatedAt, isNull);
    expect(adopted, isEmpty);
    expect(LocalProfile.read()['weight'], '70');
  });

  test('local profile is kept when the remote document is absent', () async {
    await LocalProfile.merge(<String, dynamic>{'fullName': 'Local Nour'});
    setRemote(null, null);

    final result = await buildSync().sync();

    expect(result.outcome, ProfileSyncOutcome.noRemoteProfile);
    expect(adopted, isEmpty);
    expect(LocalProfile.read()['fullName'], 'Local Nour');
  });

  test('a failing or offline fetch keeps the local profile', () async {
    await LocalProfile.merge(<String, dynamic>{'fullName': 'Local Nour'});
    UserProfileRepository.readDocument =
        (collection, uid) async => throw StateError('offline');

    final result = await buildSync().sync();

    expect(result.outcome, ProfileSyncOutcome.failed);
    expect(adopted, isEmpty);
    expect(LocalProfile.read()['fullName'], 'Local Nour');
  });

  test('no signed-in user means no fetch at all', () async {
    currentUid = null;
    UserProfileRepository.readDocument = (collection, uid) async {
      fail('readDocument must not be called without a signed-in user');
    };

    final result = await buildSync().sync();

    expect(result.outcome, ProfileSyncOutcome.noSignedInUser);
    expect(requestedUids, isEmpty);
    expect(adopted, isEmpty);
  });

  test('the document path is built only from the signed-in UID', () async {
    setRemote(null, null);

    await buildSync().sync();

    expect(requestedUids, isNotEmpty);
    expect(requestedUids, everyElement('uid-a'));
    expect(requestedUids, isNot(contains('uid-b')));
    // One read per profile document, both for the same UID.
    expect(requestedUids, hasLength(2));
  });

  test('a fetch started for one account is ignored after a UID switch',
      () async {
    final gate = Completer<void>();
    UserProfileRepository.readDocument = (collection, uid) async {
      requestedUids.add(uid);
      await gate.future;
      return collection == 'users'
          ? <String, dynamic>{'fullName': 'Old Remote'}
          : null;
    };

    final pending = buildSync().sync();
    await Future<void>.delayed(Duration.zero);
    currentUid = 'uid-b';
    gate.complete();

    final result = await pending;

    expect(result.outcome, ProfileSyncOutcome.staleIgnored);
    expect(adopted, isEmpty);
    expect(LocalProfile.read(), isEmpty);
  });

  test('a local load that has not completed is never treated as absent',
      () async {
    await LocalProfile.merge(<String, dynamic>{'fullName': 'Local Nour'});
    final localGate = Completer<Map<String, dynamic>>();
    var remoteReads = 0;
    UserProfileRepository.readDocument = (collection, uid) async {
      remoteReads++;
      return <String, dynamic>{'fullName': 'Remote Nour'};
    };

    final pending = buildSync(readLocal: () => localGate.future).sync();
    await Future<void>.delayed(Duration.zero);

    // The decision cannot run, and no remote read may start, before the local
    // load completes.
    expect(remoteReads, 0);

    localGate.complete(<String, dynamic>{'fullName': 'Local Nour'});
    final result = await pending;

    expect(result.outcome, ProfileSyncOutcome.localKept);
    expect(adopted, isEmpty);
    expect(LocalProfile.read()['fullName'], 'Local Nour');
  });

  test('a failed save is retried by the next sync (Profile open / sign-in)',
      () async {
    await LocalProfile.mergeSaved(
      <String, dynamic>{
        'fullName': 'Local Nour',
        'phoneNumber': '01000000000',
        'email': 'local@example.com',
        'country': 'EG',
        'dateOfBirth': '1996-04-12',
        'weight': '72',
        'height': '170',
      },
      now: DateTime.utc(2026, 11, 26),
    );
    final writes = <String, Map<String, dynamic>>{};
    UserProfileRepository.writeDocument = (collection, uid, data) async {
      expect(uid, 'uid-a');
      writes[collection] = data;
    };
    setRemote(null, null);

    final result = await buildSync(
      pushLocal: repository.pushLocalProfile,
    ).sync();

    expect(result.outcome, ProfileSyncOutcome.noRemoteProfile);
    expect(writes.keys, containsAll(<String>['users', 'usersExtraInfo']));
    expect(writes['users']!['updatedAt'], isA<FieldValue>());
    expect(writes['users']!['fullName'], 'Local Nour');
    expect(writes['usersExtraInfo']!['weight'], '72');
  });

  test('no push is attempted when the local profile is absent', () async {
    var pushed = false;
    setRemote(<String, dynamic>{'fullName': 'Remote Nour'}, null);

    final result = await buildSync(
      pushLocal: (uid) async {
        pushed = true;
      },
    ).sync();

    expect(result.outcome, ProfileSyncOutcome.adoptedRemote);
    expect(pushed, isFalse);
  });

  test('a local save during the fetch wins over the remote copy', () async {
    final gate = Completer<void>();
    UserProfileRepository.readDocument = (collection, uid) async {
      requestedUids.add(uid);
      await gate.future;
      return collection == 'users'
          ? <String, dynamic>{'fullName': 'Remote Nour'}
          : null;
    };

    final pending = buildSync().sync();
    await Future<void>.delayed(Duration.zero);
    await LocalProfile.mergeSaved(
      <String, dynamic>{'fullName': 'Saved During Fetch'},
      now: DateTime.utc(2026, 11, 25, 22, 26),
    );
    gate.complete();

    final result = await pending;

    expect(result.outcome, ProfileSyncOutcome.localKept);
    expect(adopted, isEmpty);
    expect(LocalProfile.read()['fullName'], 'Saved During Fetch');
    expect(
      LocalProfile.read()['updatedAt'],
      '2026-11-25T22:26:00.000Z',
    );
  });
}
