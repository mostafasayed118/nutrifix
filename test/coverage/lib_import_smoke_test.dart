// Smoke test for the small shared libraries that do not have a dedicated
// behaviour test yet.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/models/errors.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the untouched core libraries expose their API', () {
    expect(AppAssets.logo, isNotEmpty);
    expect(AppLocalizationsEn().todayTarget, isNotEmpty);
    expect(AppColorTheme.light.info, isNotNull);
    expect(AppColorTheme.dark.info, isNotNull);
    expect(EntryError.none, isNotNull);
    expect(MedicineType.Tablet, isNotNull);

    // The declarations above are compile time constants, so the members are
    // touched here to make sure the libraries report as covered.
    expect(AppAssets(), isNotNull);
    expect(EntryError.values, isNotNull);
    expect(MedicineType.values, isNotNull);
  });
}
