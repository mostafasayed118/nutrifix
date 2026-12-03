import 'package:get/get.dart';

import '../../view/reminder/new_entry/new_entry_controller.dart';

/// Registers the GetX dependencies that have not moved to Riverpod yet.
///
/// Idempotent: `main()` calls it after Firebase starts and `MyApp` calls it
/// again so widget tests that pump the app get the same container. Services
/// live in `service_providers.dart`; this function shrinks every wave until it
/// disappears.
void registerAppDependencies() {
  if (!Get.isRegistered<NewEntryController>()) {
    Get.lazyPut<NewEntryController>(
      () => NewEntryController(),
      fenix: true,
    );
  }
}
