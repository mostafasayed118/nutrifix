/// GetX registrations still used while the app finishes moving to Riverpod.
///
/// Empty since the medicine form moved to a Riverpod notifier: the remaining
/// GetX navigation, dialog and storage code does not need a registered
/// controller. This function and its calls go away with the GetX dependency.
void registerAppDependencies() {}
