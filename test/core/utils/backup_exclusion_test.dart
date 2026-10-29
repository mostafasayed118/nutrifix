import 'package:fitness_workout_app_1/core/utils/backup_exclusion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.nutrifix.app/backup');
  final originalDebugPrint = debugPrint;
  final logs = <String>[];

  setUp(() {
    logs.clear();
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        logs.add(message);
      }
    };
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('on iOS', () {
    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    });

    test('exclude passes the path and returns true', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return true;
      });

      expect(
        await BackupExclusion.exclude('/documents/progress'),
        isTrue,
      );
      expect(calls, hasLength(1));
      expect(calls.single.method, 'excludeFromBackup');
      expect(
        calls.single.arguments,
        <String, String>{'path': '/documents/progress'},
      );
    });

    test('exclude returns false without throwing when the platform refuses',
        () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => false);

      expect(
        await BackupExclusion.exclude('/documents/progress'),
        isFalse,
      );
      expect(logs, isNotEmpty);
      expect(
        logs.any((line) => line.contains('BackupExclusion.exclude')),
        isTrue,
      );
    });

    test('exclude returns false when the channel fails', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'backup_exclusion_failed');
      });

      expect(
        await BackupExclusion.exclude('/documents/progress'),
        isFalse,
      );
    });
  });

  test('exclude does nothing on Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });

    expect(
      await BackupExclusion.exclude('/documents/progress'),
      isTrue,
    );
    expect(calls, isEmpty);
  });
}
