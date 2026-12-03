import 'package:nutrifix/river_calories/new/models/nutrition_model.dart';
import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/temp_storage.dart';
import '../../../support/pump_app.dart';

/// Get snackbars need a live `GetMaterialApp`, so every case pumps a bare host
/// and drives the provider through the container it was given.
Future<ProviderContainer> _pumpHost(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpApp(
    const GetMaterialApp(home: Scaffold(body: SizedBox())),
    container: container,
  );
  await tester.pump();
  return container;
}

NutritionControllerNew _controller(ProviderContainer container) =>
    container.read(nutritionProvider.notifier);

NutritionState _state(ProviderContainer container) =>
    container.read(nutritionProvider);

NutritionModelNew _oatmeal() => NutritionModelNew(
      title: 'Oatmeal',
      description: 'A warm bowl.',
      sugar: '5 g',
      protein: '10 g',
      fibers: '4 g',
      fats: '6 g',
    );

/// The provider loads storage in [NutritionControllerNew.build], so a brand-new
/// container is the "app restarted" case.
ProviderContainer _freshContainer() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('nutrition_controller');
  });

  setUp(() async {
    NutritionControllerNew.writeOverride = null;
    await GetStorage().erase();
    Get.reset();
  });

  tearDown(() {
    NutritionControllerNew.writeOverride = null;
  });

  testWidgets('saved requests persist and delete updates storage',
      (tester) async {
    final container = await _pumpHost(tester);
    final controller = _controller(container);
    controller.setNutritionData(_oatmeal());

    expect(await controller.saveRequest(), isTrue);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(_state(container).savedRequests, hasLength(1));
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      hasLength(1),
    );

    final reloaded = _freshContainer();
    expect(_state(reloaded).savedRequests, hasLength(1));
    expect(_state(reloaded).savedRequests.single.title, 'Oatmeal');
    expect(_state(reloaded).savedRequests.single.sugar, '5 g');

    expect(await _controller(reloaded).deleteRequest(0), isTrue);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(_state(reloaded).savedRequests, isEmpty);
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      isEmpty,
    );

    final reloadedAgain = _freshContainer();
    expect(_state(reloadedAgain).savedRequests, isEmpty);
  });

  testWidgets('saving the same request twice keeps one copy', (tester) async {
    final container = await _pumpHost(tester);
    final controller = _controller(container);
    controller.setNutritionData(_oatmeal());

    expect(await controller.saveRequest(), isTrue);
    expect(await controller.saveRequest(), isTrue);
    await tester.pumpAndSettle();

    expect(_state(container).savedRequests, hasLength(1));
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      hasLength(1),
    );
  });

  testWidgets('saveRequest rolls back when the write fails', (tester) async {
    final container = await _pumpHost(tester);
    final controller = _controller(container);
    controller.setNutritionData(_oatmeal());
    NutritionControllerNew.writeOverride = (key, value) async {
      throw Exception('disk full');
    };

    expect(await controller.saveRequest(), isFalse);
    expect(_state(container).savedRequests, isEmpty);
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      isEmpty,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('deleteRequest rolls back when the write fails', (tester) async {
    await _pumpHost(tester);
    final first = NutritionModelNew(
      title: 'Oatmeal',
      description: 'A warm bowl.',
    );
    final second = NutritionModelNew(title: 'Salad', description: 'Green.');
    GetStorage().writeInMemory(NutritionControllerNew.requestsStorageKey, [
      first.toMap(),
      second.toMap(),
    ]);
    final container = _freshContainer();
    expect(_state(container).savedRequests, hasLength(2));

    NutritionControllerNew.writeOverride = (key, value) async {
      throw Exception('disk full');
    };

    expect(await _controller(container).deleteRequest(0), isFalse);
    expect(
      _state(container).savedRequests.map((request) => request.title),
      <String>['Oatmeal', 'Salad'],
    );
    await tester.pumpAndSettle();
  });

  testWidgets('a corrupt saved-requests container does not throw',
      (tester) async {
    await _pumpHost(tester);
    await GetStorage().write(
      NutritionControllerNew.requestsStorageKey,
      'not-a-list',
    );

    final container = _freshContainer();

    expect(tester.takeException(), isNull);
    expect(_state(container).savedRequests, isEmpty);
  });
}
