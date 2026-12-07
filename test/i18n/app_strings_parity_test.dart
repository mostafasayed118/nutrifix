import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

const _enArbPath = 'lib/l10n/app_en.arb';
const _arArbPath = 'lib/l10n/app_ar.arb';
const _stringsPath = 'lib/core/utils/app_strings.dart';

Map<String, String> _readArb(String path) {
  final decoded =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final entry in decoded.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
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

/// Members delegated to the attached localization or the English fallback,
/// e.g. `(_l10n ?? _en).waterIntake`.
List<String> _delegatedMembers() {
  final source = File(_stringsPath).readAsStringSync();
  return RegExp(r'\(_l10n \?\? _en\)\.([A-Za-z0-9_]+)')
      .allMatches(source)
      .map((match) => match.group(1)!)
      .toList();
}

/// Declared facade members: delegated getters/methods and const identifiers.
List<String> _readFacadeMembers() {
  final source = File(_stringsPath).readAsStringSync();
  return RegExp(r'static (?:String get |String |const String )([A-Za-z0-9_]+)')
      .allMatches(source)
      .map((match) => match.group(1)!)
      .toList();
}

void main() {
  final en = _readArb(_enArbPath);
  final ar = _readArb(_arArbPath);

  // Declared first: nothing in this file attaches localizations, so the
  // generated English localization is what backs these members.
  test('members fall back to the generated English localization', () {
    final enL10n = AppLocalizationsEn();

    expect(AppStrings.waterIntake, enL10n.waterIntake);
    expect(AppStrings.footSteps, enL10n.footSteps);
    expect(AppStrings.getStarted, enL10n.getStarted);

    expect(AppStrings.waterIntake, 'Water Intake');
    expect(AppStrings.footSteps, 'Foot Steps');
    expect(AppStrings.getStarted, 'Get Started');
  });

  test('parameterized members delegate to the English localization', () {
    final enL10n = AppLocalizationsEn();

    expect(
      AppStrings.validationFieldRequired('Email'),
      enL10n.validationFieldRequired('Email'),
    );
    expect(
      AppStrings.sleepDuration(2, 30),
      enL10n.sleepDuration(2, 30),
    );
    expect(
      AppStrings.sleepDuration(2, 30),
      isNot(AppStrings.sleepDuration(1, 1)),
    );
  });

  test('app_strings.dart is generated from the ARB source of truth', () {
    final source = File(_stringsPath).readAsStringSync();
    expect(source, startsWith('// GENERATED CODE - DO NOT MODIFY BY HAND'));
    expect(source, contains('dart run tools/generate_app_strings.dart'));
  });

  test('every ARB message key is delegated and nothing else is', () {
    final delegated = _delegatedMembers().toSet();

    final missing = en.keys.where((key) => !delegated.contains(key)).toList()
      ..sort();
    expect(missing, isEmpty, reason: 'ARB keys without a delegated member');

    final extra = delegated.where((key) => !en.containsKey(key)).toList()
      ..sort();
    expect(extra, isEmpty, reason: 'delegated members that are not ARB keys');
  });

  test('AppStrings.keys covers every ARB message key', () {
    expect(AppStrings.keys, en.keys.toSet());
  });

  test('app_en.arb and app_ar.arb carry the same key set', () {
    expect(en.keys.toSet(), ar.keys.toSet());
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
        reason: 'AppStrings keys differ only by case: $keyCollisions');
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
