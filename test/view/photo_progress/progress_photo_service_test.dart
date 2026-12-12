import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// The platform interface is what the fake below implements; it arrives
// transitively through image_picker, which this test does not import.
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_service.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_store.dart';

import '../../support/temp_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

class _FakePickerPlatform extends ImagePickerPlatform {
  XFile? picked;
  Object? error;

  @override
  Future<XFile?> getImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return picked;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;
  late _FakePickerPlatform platform;

  setUpAll(() async {
    await initIsolatedAppStorage('progress_photo_service');
    documents = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'nutrifix_photo_service_docs',
    );
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
    documents.createSync(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => documents.path,
    );
  });

  setUp(() async {
    ProgressPhotoStore.instance.resetForTest();
    await AppStorage().erase();
    platform = _FakePickerPlatform();
    ImagePickerPlatform.instance = platform;
  });

  tearDown(() {
    ProgressPhotoStore.instance.resetForTest();
    ProgressPhotoService.persistPhoto = ProgressPhotoStore.instance.add;
  });

  test('a cancelled pick returns null', () async {
    final service = ProgressPhotoService();

    expect(await service.pickAndSave(ImageSource.camera), isNull);
  });

  test('a picker failure is reported by failure kind', () async {
    platform.error = PlatformException(code: 'no-camera');
    final service = ProgressPhotoService();

    await expectLater(
      service.pickAndSave(ImageSource.camera),
      throwsA(
        isA<ProgressPhotoException>().having(
          (error) => error.failure,
          'failure',
          ProgressPhotoFailure.pickerUnavailable,
        ),
      ),
    );
  });

  test('a failed persist leaves no orphan file behind', () async {
    final sourceFile = File('${documents.path}${Platform.pathSeparator}src.jpg')
      ..writeAsBytesSync(<int>[1, 2, 3]);
    platform.picked = XFile(sourceFile.path);
    ProgressPhotoService.persistPhoto = (photo) async {
      throw StateError('store unavailable');
    };
    final service = ProgressPhotoService();

    await expectLater(
      service.pickAndSave(ImageSource.gallery),
      throwsA(
        isA<ProgressPhotoException>().having(
          (error) => error.failure,
          'failure',
          ProgressPhotoFailure.saveFailed,
        ),
      ),
    );

    final progressDir = Directory(
      '${documents.path}${Platform.pathSeparator}progress',
    );
    final leftovers = progressDir.existsSync()
        ? progressDir.listSync().whereType<File>().toList()
        : <File>[];
    expect(leftovers, isEmpty);
  });
}
