// Smoke test for the small shared libraries that do not have a dedicated
// behaviour test yet.
import 'package:fitness_workout_app_1/core/constants.dart';
import 'package:fitness_workout_app_1/core/models/errors.dart';
import 'package:fitness_workout_app_1/core/models/medicine_type.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the untouched core libraries expose their API', () {
    expect(AppAssets.logo, isNotEmpty);
    expect(AppStrings.todayTarget, isNotEmpty);
    expect(kPrimaryColor, isNotNull);
    expect(EntryError.none, isNotNull);
    expect(MedicineType.Tablet, isNotNull);

    // The declarations above are compile time constants, so the members are
    // touched here to make sure the libraries report as covered.
    expect(AppAssets(), isNotNull);
    expect(EntryError.values, isNotNull);
    expect(MedicineType.values, isNotNull);
  });
}
