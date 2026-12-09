import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

const _enArbPath = 'lib/l10n/app_en.arb';
const _arArbPath = 'lib/l10n/app_ar.arb';
const _enPath = 'lib/l10n/app_localizations_en.dart';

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

/// Members declared by the generated English localization: getters and
/// methods, e.g. `String get waterIntake` and `String sleepDuration(...)`.
List<String> _generatedMembers() {
  final source = File(_enPath).readAsStringSync();
  return <String>{
    for (final match
        in RegExp(r'String get ([A-Za-z0-9_]+)').allMatches(source))
      match.group(1)!,
    for (final match in RegExp(r'String ([A-Za-z0-9_]+)\(').allMatches(source))
      match.group(1)!,
  }.toList();
}

void main() {
  final en = _readArb(_enArbPath);
  final ar = _readArb(_arArbPath);

  test('the generated English localization carries the ARB wording', () {
    final enL10n = AppLocalizationsEn();

    expect(enL10n.waterIntake, en['waterIntake']);
    expect(enL10n.footSteps, en['footSteps']);
    expect(enL10n.getStarted, en['getStarted']);

    expect(enL10n.waterIntake, 'Water Intake');
    expect(enL10n.footSteps, 'Foot Steps');
    expect(enL10n.getStarted, 'Get Started');
  });

  test('parameterized members format their arguments', () {
    final enL10n = AppLocalizationsEn();

    expect(enL10n.validationFieldRequired('Email'), contains('Email'));
    expect(
      enL10n.sleepDuration(2, 30),
      isNot(enL10n.sleepDuration(1, 1)),
    );
  });

  test('every ARB message key is declared by the generated localization', () {
    final declared = _generatedMembers().toSet();

    final missing = en.keys.where((key) => !declared.contains(key)).toList()
      ..sort();
    expect(missing, isEmpty, reason: 'ARB keys without a generated member');

    final extra = declared.where((key) => !en.containsKey(key)).toList()
      ..sort();
    expect(extra, isEmpty, reason: 'generated members that are not ARB keys');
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

  test('generated member names are unique case-insensitively', () {
    final memberCollisions = _caseInsensitiveCollisions(_generatedMembers());
    expect(memberCollisions, isEmpty,
        reason: 'generated members differ only by case: $memberCollisions');
  });
}
