import 'dart:convert';
import 'dart:io';

import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

const _enArbPath = 'lib/l10n/app_en.arb';
const _arArbPath = 'lib/l10n/app_ar.arb';
const _stringsPath = 'lib/core/utils/app_strings.dart';
const _generatedPath = 'lib/l10n/app_localizations.dart';

Map<String, String> _readArb(String path) {
  final decoded =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final entry in decoded.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

String _unescapeDartLiteral(String source) {
  final out = StringBuffer();
  for (var i = 0; i < source.length; i++) {
    if (source[i] == r'\' && i + 1 < source.length) {
      final next = source[++i];
      switch (next) {
        case 'n':
          out.write('\n');
        case 't':
          out.write('\t');
        case 'r':
          out.write('\r');
        case "'":
          out.write("'");
        case '"':
          out.write('"');
        case r'\':
          out.write(r'\');
        default:
          out.write('\\$next');
      }
    } else {
      out.write(source[i]);
    }
  }
  return out.toString();
}

/// Reads the private `_fallbackEn` map straight from the facade source so the
/// English literals can be compared against the ARB without widening the API.
Map<String, String> _readFallbackEn() {
  final source = File(_stringsPath).readAsStringSync();
  final region = RegExp(
    r'static const Map<String, String> _fallbackEn = \{([\s\S]*?)\n  \};',
  ).firstMatch(source);
  expect(region, isNotNull,
      reason: '_fallbackEn map not found in app_strings.dart');
  final entries = RegExp(r"'([A-Za-z0-9_]+)':\s*'((?:\\.|[^'\\])*)'")
      .allMatches(region!.group(1)!);
  return {
    for (final entry in entries)
      entry.group(1)!: _unescapeDartLiteral(entry.group(2)!),
  };
}

/// Every key declared by the ARB file text, `@` metadata entries included.
List<String> _readArbKeys(String path) {
  final decoded =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return decoded.keys.toList();
}

/// Keys that differ only by case. Dart's decoder accepts them, but
/// case-insensitive JSON tooling (PowerShell `ConvertFrom-Json`, some CI
/// l10n checkers) rejects the file and humans read them as duplicates.
List<String> _caseInsensitiveCollisions(Iterable<String> keys) {
  final byLower = <String, List<String>>{};
  for (final key in keys) {
    byLower.putIfAbsent(key.toLowerCase(), () => <String>[]).add(key);
  }
  return byLower.entries
      .where((entry) => entry.value.length > 1)
      .map((entry) => entry.value.join(' / '))
      .toList()
    ..sort();
}

/// Declared facade members: plain getters and placeholder methods.
List<String> _readFacadeMembers() {
  final source = File(_stringsPath).readAsStringSync();
  return {
    ...RegExp(r'static String get ([A-Za-z0-9_]+)')
        .allMatches(source)
        .map((match) => match.group(1)!),
    ...RegExp(r'static String ([A-Za-z0-9_]+)\(')
        .allMatches(source)
        .map((match) => match.group(1)!),
  }.toList();
}

void main() {
  final en = _readArb(_enArbPath);
  final ar = _readArb(_arArbPath);

  // Declared first: nothing in this file attaches localizations, so the
  // fallback map is what backs these getters.
  test('members fall back to English when no localizations are attached', () {
    final fallback = _readFallbackEn();
    expect(fallback['waterIntake'], isNotEmpty);
    expect(fallback['footSteps'], isNotEmpty);
    expect(fallback['getStarted'], isNotEmpty);

    expect(AppStrings.waterIntake, fallback['waterIntake']);
    expect(AppStrings.footSteps, fallback['footSteps']);
    expect(AppStrings.getStarted, fallback['getStarted']);

    expect(AppStrings.waterIntake, 'Water Intake');
    expect(AppStrings.footSteps, 'Foot Steps');
    expect(AppStrings.getStarted, 'Get Started');
  });

  test('app_en.arb and app_ar.arb carry the same key set', () {
    expect(en.keys.toSet(), ar.keys.toSet());
  });

  test('every localized AppStrings member exists in the ARB files', () {
    expect(AppStrings.keys, isNotEmpty);
    expect(
      AppStrings.keys.where((key) => !en.containsKey(key)).toList(),
      isEmpty,
      reason: 'members missing from app_en.arb',
    );
    expect(
      AppStrings.keys.where((key) => !ar.containsKey(key)).toList(),
      isEmpty,
      reason: 'members missing from app_ar.arb',
    );
  });

  test('ARB English values match the facade fallback literals', () {
    final fallback = _readFallbackEn();
    expect(fallback.keys.toSet(), AppStrings.keys.toSet());

    final drift = <String>[];
    for (final key in AppStrings.keys) {
      if (en[key] != fallback[key]) {
        drift.add('$key -> arb=${en[key]} fallback=${fallback[key]}');
      }
    }
    expect(drift, isEmpty);
  });

  test('generated AppLocalizations exposes a getter per localized member', () {
    final generated = File(_generatedPath).readAsStringSync();
    // Plain members are getters; members backed by a placeholder are methods.
    final missing = AppStrings.keys.where((key) {
      final isGetter = generated.contains('String get $key;');
      final isMethod = generated.contains('String $key(');
      return !isGetter && !isMethod;
    }).toList();
    expect(missing, isEmpty);
  });

  test('ARB keys are unique case-insensitively in every locale', () {
    for (final path in [_enArbPath, _arArbPath]) {
      final collisions = _caseInsensitiveCollisions(_readArbKeys(path));
      expect(collisions, isEmpty,
          reason: '$path has keys that differ only by case: $collisions');
    }
  });

  test('AppStrings member names are unique case-insensitively', () {
    final memberCollisions = _caseInsensitiveCollisions(_readFacadeMembers());
    expect(memberCollisions, isEmpty,
        reason: 'AppStrings members differ only by case: $memberCollisions');

    final keyCollisions = _caseInsensitiveCollisions(AppStrings.keys);
    expect(keyCollisions, isEmpty,
        reason: 'AppStrings fallback keys differ only by case: $keyCollisions');
  });

  test('no ARB key is a case-variant of an AppStrings member', () {
    for (final locale in {'app_en.arb': en, 'app_ar.arb': ar}.entries) {
      for (final member in AppStrings.keys) {
        final variants = locale.value.keys
            .where((key) => key.toLowerCase() == member.toLowerCase())
            .toList();
        expect(variants, [member],
            reason: '${locale.key} has a case-variant of "$member": $variants');
      }
    }
  });
}
