import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Thrown when an update names a medicine that is not stored (P30
/// strict collision rule: fail loudly instead of a silent no-op).
class MedicineNotFoundException implements Exception {
  const MedicineNotFoundException(this.medicineName);

  final String? medicineName;

  @override
  String toString() =>
      'MedicineNotFoundException: no medicine named "$medicineName" exists.';
}

/// Thrown when adding a medicine whose name is already stored (P30
/// strict collision rule: fail loudly instead of appending a copy).
class MedicineAlreadyExistsException implements Exception {
  const MedicineAlreadyExistsException(this.medicineName);

  final String? medicineName;

  @override
  String toString() =>
      'MedicineAlreadyExistsException: "$medicineName" already exists.';
}

class MedicineState {
  const MedicineState({
    this.medicines = const <Medicine>[],
    this.skippedRescheduleNames = const <String>[],
  });

  final List<Medicine> medicines;

  /// Medicines whose exact alarm could not be rescheduled because the
  /// exact-alarm permission is missing. The Reminder Home banner reads this.
  final List<String> skippedRescheduleNames;

  MedicineState copyWith({
    List<Medicine>? medicines,
    List<String>? skippedRescheduleNames,
  }) {
    return MedicineState(
      medicines: medicines ?? this.medicines,
      skippedRescheduleNames:
          skippedRescheduleNames ?? this.skippedRescheduleNames,
    );
  }
}

final NotifierProvider<MedicineController, MedicineState> medicineProvider =
    NotifierProvider<MedicineController, MedicineState>(MedicineController.new);

class MedicineController extends Notifier<MedicineState> {
  MedicineController({Storage? storage})
      : _storage = storage ?? DriftStorage.forApp();

  /// Raw medicine entries live outside the namespaced store, so this seam
  /// keeps their key and `StringList` format.
  final Storage _storage;

  static const String storageKey = 'medicines';

  /// Test seam for notification cancellation; defaults to the plugin channel.
  @visibleForTesting
  static Future<void> Function(int id) cancelNotification =
      _cancelPlatformNotification;

  static Future<void> _cancelPlatformNotification(int id) =>
      FlutterLocalNotificationsPlugin().cancel(id: id);

  @visibleForTesting
  static void resetNotificationCanceller() {
    cancelNotification = _cancelPlatformNotification;
  }

  Future<void> _queue = Future<void>.value();

  List<Medicine> get medicines => state.medicines;

  List<String> get skippedRescheduleNames => state.skippedRescheduleNames;

  @override
  MedicineState build() {
    _queue = Future<void>.value();
    unawaited(load());
    return const MedicineState();
  }

  void setSkippedRescheduleNames(List<String> names) {
    state = state.copyWith(skippedRescheduleNames: List<String>.of(names));
  }

  /// Replaces the in-memory list without touching storage.
  void setMedicines(List<Medicine> medicines) {
    state = state.copyWith(medicines: List<Medicine>.of(medicines));
  }

  /// Drops the in-memory copy when the account is wiped. The raw entry is
  /// removed by [UserDataReset].
  void clearAccountState() {
    state = state.copyWith(medicines: const <Medicine>[]);
  }

  /// Reads the persisted reminders back into the list.
  Future<void> load() => _serialize(_load);

  Future<void> _load() async {
    try {
      await _storage.ensureReady();
      final Object? stored = _storage.getRaw(storageKey);
      if (stored == null || !ref.mounted) {
        return;
      }
      if (stored is! List) {
        // Unified corrupted-container policy (P34): discard the corrupt
        // container, log it, and start empty. The next successful write
        // replaces it with the clean list shape.
        AppLogger.error(
          'MedicineController.load container',
          'Discarding corrupted medicines container '
              '(${stored.runtimeType}); starting empty.',
        );
        if (!ref.mounted) {
          return;
        }
        state = state.copyWith(medicines: const <Medicine>[]);
        return;
      }
      final List<String> jsonList = stored.whereType<String>().toList();
      final List<Medicine> loaded = <Medicine>[];
      bool skippedCorruptEntry = jsonList.length != stored.length;
      for (final String jsonMedicine in jsonList) {
        try {
          loaded.add(
            Medicine.fromJson(jsonDecode(jsonMedicine) as Map<String, dynamic>),
          );
        } catch (error) {
          skippedCorruptEntry = true;
          AppLogger.error('MedicineController.load entry', error);
        }
      }
      state = state.copyWith(medicines: loaded);
      if (skippedCorruptEntry && !await _persist()) {
        AppLogger.error(
          'MedicineController.load sanitize',
          'Could not rewrite the cleaned reminder list.',
        );
      }
    } catch (error) {
      AppLogger.error('MedicineController.load', error);
    }
  }

  /// Kept under its original name so existing callers keep working.
  Future<void> makeMedicineList() => load();

  /// Appends [newMedicine] only after it is safely persisted.
  ///
  /// Strict collision rule (owner decision, P30): a name that already
  /// exists is rejected with [MedicineAlreadyExistsException] instead
  /// of appending a duplicate. Matching is exact, like [removeMedicine]
  /// and [updateMedicine]; looser duplicate checks (trimmed,
  /// case-insensitive) stay the caller's job before the save. Storage
  /// write failures still return `false` as before.
  Future<bool> updateMedicineList(Medicine newMedicine) {
    return _serialize(() async {
      try {
        await _storage.ensureReady();
        final List<String> jsonList = _storedList();
        for (final json in jsonList) {
          try {
            final stored =
                Medicine.fromJson(jsonDecode(json) as Map<String, dynamic>);
            if (stored.medicineName == newMedicine.medicineName) {
              throw MedicineAlreadyExistsException(newMedicine.medicineName);
            }
          } catch (error) {
            if (error is MedicineAlreadyExistsException) {
              rethrow;
            }
            // Keep corrupt entries so a separate load can report them.
          }
        }
        jsonList.add(jsonEncode(newMedicine.toJson()));
        if (!await _storage.setRaw(storageKey, jsonList)) {
          AppLogger.error(
            'MedicineController.updateMedicineList',
            'Storage rejected the reminder write.',
          );
          return false;
        }
        if (!ref.mounted) {
          return false;
        }
        state = state.copyWith(
          medicines: <Medicine>[...state.medicines, newMedicine],
        );
        return true;
      } on MedicineAlreadyExistsException {
        rethrow;
      } catch (error) {
        AppLogger.error('MedicineController.updateMedicineList', error);
        return false;
      }
    });
  }

  /// Removes [tobeRemoved] from storage first, then memory and the OS alarms.
  Future<bool> removeMedicine(Medicine tobeRemoved) {
    return _serialize(() async {
      try {
        await _storage.ensureReady();
        final List<String> stored = _storedList();
        final List<String> next = stored.where((json) {
          try {
            final Medicine medicine =
                Medicine.fromJson(jsonDecode(json) as Map<String, dynamic>);
            return medicine.medicineName != tobeRemoved.medicineName;
          } catch (_) {
            // Keep corrupt entries so a separate load can report them.
            return true;
          }
        }).toList();
        if (!await _storage.setRaw(storageKey, next)) {
          AppLogger.error(
            'MedicineController.removeMedicine',
            'Storage rejected the reminder write.',
          );
          return false;
        }
        if (!ref.mounted) {
          return false;
        }
        state = state.copyWith(
          medicines: state.medicines
              .where(
                (Medicine medicine) =>
                    medicine.medicineName != tobeRemoved.medicineName,
              )
              .toList(),
          skippedRescheduleNames: state.skippedRescheduleNames
              .where((String name) => name != tobeRemoved.medicineName)
              .toList(),
        );
        await _cancelNotifications(tobeRemoved);
        return true;
      } catch (error) {
        AppLogger.error('MedicineController.removeMedicine', error);
        return false;
      }
    });
  }

  /// Replaces the stored entry whose name matches [original] with [updated].
  ///
  /// Medicines have no record id, so the original name is the identity (the
  /// same match [removeMedicine] uses). Notification alarms are NOT touched
  /// here: the caller cancels the old medicine's alarms and schedules the
  /// updated one's, mirroring how creation persists before scheduling.
  /// Returns `false` without changing memory or storage when the write is
  /// rejected. Strict collision rule (owner decision, P30): when no entry
  /// matches, throws [MedicineNotFoundException] with nothing changed,
  /// instead of returning `false` silently.
  Future<bool> updateMedicine(Medicine original, Medicine updated) {
    return _serialize(() async {
      try {
        await _storage.ensureReady();
        final List<String> stored = _storedList();
        final List<String> next = List<String>.of(stored);
        var index = -1;
        for (var i = 0; i < stored.length; i++) {
          try {
            final Medicine medicine = Medicine.fromJson(
                jsonDecode(stored[i]) as Map<String, dynamic>);
            if (medicine.medicineName == original.medicineName) {
              index = i;
              break;
            }
          } catch (_) {
            // Keep corrupt entries so a separate load can report them.
          }
        }
        if (index == -1) {
          throw MedicineNotFoundException(original.medicineName);
        }
        next[index] = jsonEncode(updated.toJson());
        if (!await _storage.setRaw(storageKey, next)) {
          AppLogger.error(
            'MedicineController.updateMedicine',
            'Storage rejected the reminder write.',
          );
          return false;
        }
        if (!ref.mounted) {
          return false;
        }
        final medicines = List<Medicine>.of(state.medicines);
        final memoryIndex = medicines.indexWhere(
          (Medicine medicine) => medicine.medicineName == original.medicineName,
        );
        if (memoryIndex == -1) {
          medicines.insert(
            index < medicines.length ? index : medicines.length,
            updated,
          );
        } else {
          medicines[memoryIndex] = updated;
        }
        state = state.copyWith(
          medicines: medicines,
          skippedRescheduleNames: state.skippedRescheduleNames
              .map(
                (String name) => name == original.medicineName
                    ? updated.medicineName ?? name
                    : name,
              )
              .toList(),
        );
        return true;
      } on MedicineNotFoundException {
        rethrow;
      } catch (error) {
        AppLogger.error('MedicineController.updateMedicine', error);
        return false;
      }
    });
  }

  Future<void> _cancelNotifications(Medicine medicine) async {
    final List<dynamic>? ids = medicine.notificationIDs;
    final int interval = medicine.interval ?? 0;
    if (ids == null || interval <= 0) {
      return;
    }
    final int scheduled = (24 / interval).floor();
    final int count = scheduled < ids.length ? scheduled : ids.length;
    for (int i = 0; i < count; i++) {
      final int? id = int.tryParse(ids[i].toString());
      if (id == null) {
        continue;
      }
      try {
        await cancelNotification(id);
      } catch (error) {
        // One failing platform call must not skip the remaining reminders.
        AppLogger.error('MedicineController.cancel notification $id', error);
      }
    }
  }

  /// The stored medicine entries, as a mutable copy.
  List<String> _storedList() {
    final Object? stored = _storage.getRaw(storageKey);
    if (stored == null) {
      return <String>[];
    }
    if (stored is! List) {
      // Unified corrupted-container policy (P34): discard, log, and
      // treat the container as empty so the next write is clean.
      AppLogger.error(
        'MedicineController.storage',
        'Discarding corrupted medicines container '
            '(${stored.runtimeType}); treating it as empty.',
      );
      return <String>[];
    }
    final List<String> strings = stored.whereType<String>().toList();
    if (strings.length != stored.length) {
      AppLogger.error(
        'MedicineController.storage',
        'Discarding non-string entries from the corrupted medicines '
            'container.',
      );
    }
    return strings;
  }

  Future<bool> _persist() async {
    try {
      return await _storage.setRaw(
        storageKey,
        state.medicines.map((Medicine m) => jsonEncode(m.toJson())).toList(),
      );
    } catch (error) {
      AppLogger.error('MedicineController.persist', error);
      return false;
    }
  }

  /// Serializes read-modify-write cycles so concurrent saves cannot drop one.
  Future<T> _serialize<T>(Future<T> Function() action) {
    final Completer<T> completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stack) {
        completer.completeError(error, stack);
      }
    });
    return completer.future;
  }
}
