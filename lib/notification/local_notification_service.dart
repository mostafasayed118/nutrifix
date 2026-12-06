import 'dart:async';
import 'dart:convert';

import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/notification/notification_history_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalTimeZoneUnavailableException implements Exception {
  const LocalTimeZoneUnavailableException();
}

class LocalNotificationService {
  /// How many received taps [history] keeps.
  static const int historyLimit = NotificationHistoryStore.limit;

  static FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static StreamController<NotificationResponse> streamController =
      StreamController<NotificationResponse>.broadcast();
  static bool permissionGranted = true;
  static bool timeZoneFallback = false;

  /// Received notification taps, newest first, capped at [historyLimit].
  ///
  /// [streamController] is a broadcast stream with no replay, so a screen that
  /// mounts after a tap happened (or is reopened) would never see it. The
  /// history lives in [NotificationHistoryStore] instead of in a widget so it
  /// outlives the screen — and the process: entries persist across restarts.
  static ValueNotifier<List<NotificationHistoryEntry>> get history =>
      NotificationHistoryStore.history;

  static onTap(NotificationResponse notificationResponse) {
    NotificationHistoryStore.record(
      NotificationHistoryStore.entryForTap(notificationResponse),
    );
    streamController.add(notificationResponse);
  }

  /// Drops every entry in [history] (memory; the account wipe also removes
  /// the persisted copy).
  static void clearHistory() {
    NotificationHistoryStore.clearMemory();
  }

  /// Runs in a separate background isolate, so neither the in-memory
  /// [streamController] nor [history] can reach the UI isolate. Intentionally a
  /// no-op: taps that land while the app is backgrounded are not recorded;
  /// only foreground taps and the cold-launch tap replayed in [init] are.
  @pragma('vm:entry-point')
  static void onBackgroundTap(NotificationResponse response) {}

  static Future init() async {
    try {
      tz.initializeTimeZones();
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
      timeZoneFallback = false;
    } catch (error) {
      timeZoneFallback = true;
      AppLogger.error('LocalNotificationService.timezone', error);
      tz.setLocalLocation(tz.UTC);
    }

    InitializationSettings settings = const InitializationSettings(
      android: AndroidInitializationSettings("@mipmap/ic_launcher"),
      iOS: DarwinInitializationSettings(),
    );
    await flutterLocalNotificationsPlugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: onTap,
      onDidReceiveBackgroundNotificationResponse: onBackgroundTap,
    );

    // Load the persisted tap history, then replay a tap that cold-launched
    // the app through the same recording path (record() dedupes it against
    // the callback above when both fire).
    try {
      await NotificationHistoryStore.load();
      final launchDetails = await flutterLocalNotificationsPlugin
          .getNotificationAppLaunchDetails();
      final launchResponse = launchDetails?.notificationResponse;
      if (launchDetails?.didNotificationLaunchApp == true &&
          launchResponse != null) {
        onTap(launchResponse);
      }
    } catch (error) {
      AppLogger.error('LocalNotificationService.history', error);
    }
  }

  /// Reminders scheduled while the local zone is unknown would fire at UTC.
  static void requireLocalTimeZone() {
    if (timeZoneFallback) {
      throw const LocalTimeZoneUnavailableException();
    }
  }

  /// Test seam for the notification-permission answer.
  @visibleForTesting
  static Future<bool> Function()? requestPermissionOverride;

  /// Requests notification permission when the user first schedules a
  /// reminder, instead of blocking the first frame at startup.
  static Future<bool> requestPermission() async {
    final override = requestPermissionOverride;
    if (override != null) {
      return override();
    }
    final androidGranted = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    final iosGranted = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    permissionGranted = androidGranted ?? iosGranted ?? true;
    return permissionGranted;
  }

  static tz.TZDateTime nextOccurrence({
    required int hour,
    required int minute,
    required tz.TZDateTime now,
  }) {
    var occurrence = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!occurrence.isAfter(now)) {
      occurrence = tz.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }
    return occurrence;
  }

  /// Cancels every scheduled and shown notification.
  static Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  //basic Notification
  static Future showBasicNotification({
    int id = 0,
    String? title,
    String? body,
    String? payload,
  }) async {
    AndroidNotificationDetails android = AndroidNotificationDetails(
      // to control the notification
      'main_channel',
      'Main channel',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('sound.wav'.split('.').first),
    );
    NotificationDetails details = NotificationDetails(android: android);

    // Synthesize a history payload when the caller gave none, so taps on
    // basic notifications (e.g. the profile test notification) are recorded
    // with their real title/body instead of as unknown.
    final effectivePayload = payload ??
        jsonEncode({'kind': 'basic', 'title': title ?? '', 'body': body ?? ''});

    await flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: effectivePayload,
    );
  }
}
