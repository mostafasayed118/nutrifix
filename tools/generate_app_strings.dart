// Generates lib/core/utils/app_strings.dart from the ARB source of truth.
//
// Run with:
//   dart run tools/generate_app_strings.dart
import 'dart:convert';
import 'dart:io';

const _arbPath = 'lib/l10n/app_en.arb';
const _localizationsPath = 'lib/l10n/app_localizations.dart';
const _outputPath = 'lib/core/utils/app_strings.dart';

/// Members that are technical identifiers rather than display text, so they
/// do not live in the ARB files. They are emitted at the end of the class.
const _nonArbMembersBlock = '''
  // Technical identifiers: not display text, so they stay `const`.
  static const String fontFamilyPoppins = 'Poppins';

  /// Body text. DS00 uses Poppins for Latin; Arabic glyphs fall back to
  /// [fontFamilyCairo] through the theme's fontFamilyFallback.
  static const String fontFamilyBody = 'Poppins';
  static const String fontFamilyCairo = 'Cairo';
  static const String fontFamilyKhand = 'Khand';
  static const String onBoardingkey = 'onBoarding';''';

final _getterPattern = RegExp(r'^String get ([A-Za-z0-9_]+);$');
final _methodPattern = RegExp(r'^String ([A-Za-z0-9_]+)\((.*)\);$');

Future<void> main() async {
  final arbKeys = _readArbMessageKeys();
  final members = _readLocalizationMembers();

  final arbKeySet = arbKeys.toSet();
  final localized =
      members.where((member) => arbKeySet.contains(member.name)).toList();

  final missing =
      arbKeySet.difference(localized.map((member) => member.name).toSet());
  if (missing.isNotEmpty) {
    stderr.writeln(
      'No generated AppLocalizations member for ARB keys: '
      '${missing.toList()..sort()}',
    );
    exitCode = 1;
    return;
  }

  final nonArbNames = RegExp(r'static const String ([A-Za-z0-9_]+)')
      .allMatches(_nonArbMembersBlock)
      .map((match) => match.group(1)!)
      .toList();
  final collisions = nonArbNames.where(arbKeySet.contains).toList();
  if (collisions.isNotEmpty) {
    stderr.writeln(
      'Non-ARB members collide with ARB message keys: $collisions',
    );
    exitCode = 1;
    return;
  }

  File(_outputPath).writeAsStringSync(_render(localized));

  final format = await Process.run(
    Platform.resolvedExecutable,
    ['format', _outputPath],
  );
  stdout.write(format.stdout);
  stderr.write(format.stderr);
  if (format.exitCode != 0) {
    exitCode = format.exitCode;
  }
}

/// Message keys of the English ARB, `@` metadata entries excluded.
List<String> _readArbMessageKeys() {
  final decoded =
      jsonDecode(File(_arbPath).readAsStringSync()) as Map<String, dynamic>;
  return [
    for (final key in decoded.keys)
      if (!key.startsWith('@')) key,
  ];
}

/// String members of the abstract [AppLocalizations], in declaration order.
List<_Member> _readLocalizationMembers() {
  final members = <_Member>[];
  for (final line in File(_localizationsPath).readAsLinesSync()) {
    final trimmed = line.trim();
    final getter = _getterPattern.firstMatch(trimmed);
    if (getter != null) {
      members.add(_Member.getter(getter.group(1)!));
      continue;
    }
    final method = _methodPattern.firstMatch(trimmed);
    if (method != null) {
      members.add(_Member.method(method.group(1)!, method.group(2)!));
    }
  }
  return members;
}

/// Parameter names of a `Type name, Type name` list, defaults and optional
/// brackets stripped.
List<String> _parameterNames(String parameters) {
  return parameters
      .replaceAll(RegExp(r'[\[\]{}]'), '')
      .split(',')
      .map((parameter) => parameter.split('=').first.trim())
      .where((parameter) => parameter.isNotEmpty)
      .map((parameter) => parameter.split(RegExp(r'\s+')).last)
      .toList();
}

String _renderMember(_Member member) {
  final parameters = member.parameters;
  if (parameters == null) {
    return '  static String get ${member.name} => '
        '(_l10n ?? _en).${member.name};';
  }
  final arguments = _parameterNames(parameters).join(', ');
  return '  static String ${member.name}($parameters) => '
      '(_l10n ?? _en).${member.name}($arguments);';
}

String _render(List<_Member> members) {
  final names = members.map((member) => member.name).toList();
  final out = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('//')
    ..writeln('// Regenerate with:')
    ..writeln('//   dart run tools/generate_app_strings.dart')
    ..writeln()
    ..writeln("import 'package:nutrifix/l10n/app_localizations.dart';")
    ..writeln("import 'package:nutrifix/l10n/app_localizations_en.dart';")
    ..writeln()
    ..writeln('/// Locale-aware facade over the ARB files.')
    ..writeln('///')
    ..writeln('/// Localized members resolve through the [AppLocalizations]')
    ..writeln(
        '/// attached with [attach]. Before one is attached they return the')
    ..writeln('/// generated English localization, so the ARB stays the single')
    ..writeln('/// source of truth.')
    ..writeln('class AppStrings {')
    ..writeln('  AppStrings._();')
    ..writeln()
    ..writeln('  static AppLocalizations? _l10n;')
    ..writeln()
    ..writeln('  static final AppLocalizations _en = AppLocalizationsEn();')
    ..writeln()
    ..writeln(
        '  /// Attaches the localizations used by every localized member.')
    ..writeln('  static void attach(AppLocalizations l10n) => _l10n = l10n;')
    ..writeln()
    ..writeln('  /// Names of every localized member.')
    ..writeln('  static Set<String> get keys => _keys;')
    ..writeln()
    ..writeln('  static const Set<String> _keys = <String>{');
  for (final name in names) {
    out.writeln("    '$name',");
  }
  out
    ..writeln('  };')
    ..writeln();
  for (final member in members) {
    out.writeln(_renderMember(member));
  }
  out
    ..writeln()
    ..writeln(_nonArbMembersBlock)
    ..writeln('}');
  return out.toString();
}

class _Member {
  _Member.getter(this.name) : parameters = null;

  _Member.method(this.name, this.parameters);

  final String name;
  final String? parameters;
}
