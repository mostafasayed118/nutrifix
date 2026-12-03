import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/new/models/nutrition_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/temp_storage.dart';
import '../../../support/pump_app.dart';

Future<void> _pumpHost(WidgetTester tester) async {
  await tester.pumpApp(
    const GetMaterialApp(home: Scaffold(body: SizedBox())),
  );
  await tester.pump();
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
    await _pumpHost(tester);
    final controller = NutritionControllerNew()..onInit();
    controller.nutritionData.value = NutritionModelNew(
      title: 'Oatmeal',
      description: 'A warm bowl.',
      sugar: '5 g',
      protein: '10 g',
      fibers: '4 g',
      fats: '6 g',
    );

    controller.saveRequest();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(controller.savedRequests, hasLength(1));
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      hasLength(1),
    );

    final reloaded = NutritionControllerNew()..onInit();
    expect(reloaded.savedRequests, hasLength(1));
    expect(reloaded.savedRequests.single.title, 'Oatmeal');
    expect(reloaded.savedRequests.single.sugar, '5 g');

    reloaded.deleteRequest(0);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(reloaded.savedRequests, isEmpty);
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      isEmpty,
    );

    final reloadedAgain = NutritionControllerNew()..onInit();
    expect(reloadedAgain.savedRequests, isEmpty);
  });

  testWidgets('saving the same request twice keeps one copy', (tester) async {
    await _pumpHost(tester);
    final controller = NutritionControllerNew()..onInit();
    controller.nutritionData.value = NutritionModelNew(
      title: 'Oatmeal',
      description: 'A warm bowl.',
      sugar: '5 g',
      protein: '10 g',
      fibers: '4 g',
      fats: '6 g',
    );

    expect(await controller.saveRequest(), isTrue);
    expect(await controller.saveRequest(), isTrue);
    await tester.pumpAndSettle();

    expect(controller.savedRequests, hasLength(1));
    expect(
      GetStorage().read<List>(NutritionControllerNew.requestsStorageKey),
      hasLength(1),
    );
  });

  testWidgets('saveRequest rolls back when the write fails', (tester) async {
    await _pumpHost(tester);
    final controller = NutritionControllerNew()..onInit();
    controller.nutritionData.value = NutritionModelNew(
      title: 'Oatmeal',
      description: 'A warm bowl.',
      sugar: '5 g',
      protein: '10 g',
      fibers: '4 g',
      fats: '6 g',
    );
    NutritionControllerNew.writeOverride = (key, value) async {
      throw Exception('disk full');
    };

    expect(await controller.saveRequest(), isFalse);
    expect(controller.savedRequests, isEmpty);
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
    final controller = NutritionControllerNew()..onInit();
    expect(controller.savedRequests, hasLength(2));

    NutritionControllerNew.writeOverride = (key, value) async {
      throw Exception('disk full');
    };

    expect(await controller.deleteRequest(0), isFalse);
    expect(
      controller.savedRequests.map((request) => request.title),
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

    final controller = NutritionControllerNew()..onInit();

    expect(tester.takeException(), isNull);
    expect(controller.savedRequests, isEmpty);
  });
}
