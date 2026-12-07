import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';

/// Singleton holder for the one [SleepAlarmRepository] instance.
///
/// The provider and every caller share [instance]; the class exposes no
/// behaviour of its own.
class SleepAlarmStore {
  const SleepAlarmStore._();

  /// The one repository shared by the provider and all callers.
  static final SleepAlarmRepository instance = SleepAlarmRepository();
}
