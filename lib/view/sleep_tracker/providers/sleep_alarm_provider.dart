import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';

/// The single sleep alarm repository, shared with the static façade.
///
/// The provider returns [SleepAlarmStore.instance] instead of building
/// its own repository so feature widgets and façade callers never see
/// divergent state.
final Provider<SleepAlarmRepository> sleepAlarmProvider =
    Provider<SleepAlarmRepository>(
  (ref) => SleepAlarmStore.instance,
  name: 'sleepAlarm',
);
