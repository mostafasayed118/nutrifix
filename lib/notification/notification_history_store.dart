import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// One tapped notification as recorded for the history screen.
///
/// Taps are recorded with the time they were tapped (`receivedAt`): the
/// plugin never reports a delivery time to Dart, and scheduled notifications
/// here repeat daily/weekly, so a tap has no unique occurrence to attribute.
/// The payload's own `scheduledFor` is kept verbatim for context.
class NotificationHistoryEntry {
  const NotificationHistoryEntry({
    required this.receivedAt,
    this.notificationId,
    this.kind = 'unknown',
    this.title,
    this.body,
    this.payload,
    this.scheduledFor,
    this.source = 'tap',
  });

  final DateTime receivedAt;
  final int? notificationId;

  /// `medicine`, `sleep_bedtime`, `sleep_wake`, `basic`, or `unknown` for
  /// taps whose payload carries no kind (including legacy plain payloads).
  final String kind;
  final String? title;
  final String? body;
  final String? payload;
  final String? scheduledFor;

  /// How the entry was captured: `tap` (only source today).
  final String source;

  String get identityKey =>
      '${receivedAt.microsecondsSinceEpoch}|$notificationId|${payload ?? ''}';

  Map<String, dynamic> toJson() => {
        'receivedAt': receivedAt.toIso8601String(),
        'notificationId': notificationId,
        'kind': kind,
        'title': title,
        'body': body,
        'payload': payload,
        'scheduledFor': scheduledFor,
        'source': source,
      };

  /// Parses a persisted history entry.
  ///
  /// Throws a [FormatException] when `receivedAt` is missing/unparseable or a
  /// present field has the wrong type: [NotificationHistoryStore.load]
  /// catches per entry and drops it. Fields added after the first persisted
  /// entries (`kind`, `source`) keep their defaults, and a numeric-string
  /// `notificationId` from older JSON is normalized to an int.
  factory NotificationHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawReceivedAt = json['receivedAt'];
    final receivedAt =
        rawReceivedAt is String ? DateTime.tryParse(rawReceivedAt) : null;
    if (receivedAt == null) {
      throw FormatException(
        'NotificationHistoryEntry.receivedAt is required and must be an '
        'ISO-8601 string',
        json,
      );
    }
    return NotificationHistoryEntry(
      receivedAt: receivedAt,
      notificationId: _intOrNull(json['notificationId'], json),
      kind: _stringOrDefault(json['kind'], 'unknown', 'kind', json),
      title: _stringOrNull(json['title'], 'title', json),
      body: _stringOrNull(json['body'], 'body', json),
      payload: _stringOrNull(json['payload'], 'payload', json),
      scheduledFor: _stringOrNull(json['scheduledFor'], 'scheduledFor', json),
      source: _stringOrDefault(json['source'], 'tap', 'source', json),
    );
  }

  static int? _intOrNull(Object? value, Map<String, dynamic> json) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException(
      'NotificationHistoryEntry.notificationId must be an integer',
      json,
    );
  }

  static String _stringOrDefault(
    Object? value,
    String fallback,
    String key,
    Map<String, dynamic> json,
  ) {
    if (value == null) {
      return fallback;
    }
    if (value is String) {
      return value;
    }
    throw FormatException(
        'NotificationHistoryEntry.$key must be a string', json);
  }

  static String? _stringOrNull(
    Object? value,
    String key,
    Map<String, dynamic> json,
  ) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException(
        'NotificationHistoryEntry.$key must be a string', json);
  }
}

/// Persistent, account-scoped history of tapped notifications.
///
/// Recording is memory-first: a tap updates [history] synchronously (so the
/// history screen sees it immediately) and persists in the background through
/// a serialized queue. A generation counter makes queued writes harmless
/// after an account wipe: writes started before [clearMemory] are skipped,
/// so a logout can never resurrect the previous account's history.
class NotificationHistoryStore {
  static const String storageKey = 'notificationHistory';

  /// How many entries the history keeps, newest first.
  static const int limit = 20;

  /// Newest-first entries, for the history screen to listen to.
  static final ValueNotifier<List<NotificationHistoryEntry>> history =
      ValueNotifier<List<NotificationHistoryEntry>>(
    const <NotificationHistoryEntry>[],
  );

  static final List<NotificationHistoryEntry> _entries =
      <NotificationHistoryEntry>[];
  static bool _loaded = false;
  static int _generation = 0;
  static Future<void> _queue = Future<void>.value();

  /// Builds the entry a tap records. A JSON payload (enriched at schedule
  /// time) supplies kind/title/body; anything else stays `unknown` with no
  /// invented title.
  static NotificationHistoryEntry entryForTap(
    NotificationResponse response, {
    DateTime? receivedAt,
  }) {
    var kind = 'unknown';
    String? title;
    String? body;
    String? scheduledFor;
    final payload = response.payload;
    if (payload != null) {
      try {
        final decoded = jsonDecode(payload);
        if (decoded is Map) {
          kind = decoded['kind']?.toString() ?? 'unknown';
          title = decoded['title']?.toString();
          body = decoded['body']?.toString();
          scheduledFor = decoded['scheduledFor']?.toString();
        }
      } catch (_) {
        // Plain legacy payloads carry no metadata; keep them unknown.
      }
    }
    return NotificationHistoryEntry(
      receivedAt: receivedAt ?? DateTime.now(),
      notificationId: response.id,
      kind: kind,
      title: title,
      body: body,
      payload: payload,
      scheduledFor: scheduledFor,
    );
  }

  /// Records [entry] in memory right away and persists it in the background.
  ///
  /// A keyed tap delivered twice (foreground callback plus launch-details
  /// replay for a cold start) records once: same notification id and payload
  /// within a few seconds is the same tap.
  static NotificationHistoryEntry record(NotificationHistoryEntry entry) {
    if (entry.notificationId != null) {
      for (final existing in _entries) {
        if (existing.notificationId == entry.notificationId &&
            existing.payload == entry.payload &&
            entry.receivedAt.difference(existing.receivedAt).abs() <=
                const Duration(seconds: 10)) {
          return existing;
        }
      }
    }
    _entries.insert(0, entry);
    if (_entries.length > limit) {
      _entries.removeRange(limit, _entries.length);
    }
    _publish();
    final generation = _generation;
    _queue = _queue.then((_) => _persist(generation));
    return entry;
  }

  /// Loads the persisted entries once, merged with anything already recorded
  /// in memory before the first load finished.
  static Future<void> load() async {
    if (_loaded) {
      return;
    }
    final generation = _generation;
    try {
      await AppStorage.init();
      if (generation != _generation) {
        return;
      }
      final stored = AppStorage().read<Object?>(storageKey);
      final merged = <String, NotificationHistoryEntry>{};
      if (stored != null && stored is! List) {
        // Unified corrupted-container policy (P34): discard, log, and
        // start empty.
        AppLogger.error(
          'NotificationHistoryStore.load container',
          'Discarding corrupted notification history container '
              '(${stored.runtimeType}); starting empty.',
        );
      }
      if (stored is List) {
        for (final item in stored) {
          if (item is Map) {
            try {
              final entry = NotificationHistoryEntry.fromJson(
                Map<String, dynamic>.from(item),
              );
              merged[entry.identityKey] = entry;
            } catch (error) {
              AppLogger.error('NotificationHistoryStore.load item', error);
            }
          }
        }
      }
      for (final entry in _entries) {
        merged[entry.identityKey] = entry;
      }
      final sorted = merged.values.toList()
        ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
      _entries
        ..clear()
        ..addAll(sorted.take(limit));
      _loaded = true;
      _publish();
    } catch (error) {
      AppLogger.error('NotificationHistoryStore.load', error);
    }
  }

  /// Empties the in-memory history. Storage removal is the account wipe's
  /// job (it owns the key); queued writes from before the clear are skipped
  /// via the generation guard so they cannot resurrect entries.
  static void clearMemory() {
    _generation++;
    _entries.clear();
    _loaded = true;
    _publish();
  }

  @visibleForTesting
  static void resetForTest() {
    _generation++;
    _entries.clear();
    _loaded = false;
    _publish();
  }

  /// Completes once every persist queued so far has run.
  @visibleForTesting
  static Future<void> flushPersist() => _queue;

  static void _publish() {
    history.value = List<NotificationHistoryEntry>.unmodifiable(_entries);
  }

  static Future<void> _persist(int generation) async {
    if (generation != _generation) {
      return;
    }
    try {
      if (!_loaded) {
        await load();
      }
      if (generation != _generation) {
        return;
      }
      await AppStorage().write(
        storageKey,
        _entries.map((entry) => entry.toJson()).toList(),
      );
    } catch (error) {
      AppLogger.error('NotificationHistoryStore._persist', error);
    }
  }
}
