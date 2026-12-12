import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every colour in feature code must come from an `AppColorTheme` token
/// (`context.appColors`) so the dark theme can re-tone the whole app. This
/// test is the regression guard: it walks `lib/` and fails on any raw colour
/// literal that sneaks back in.
final RegExp _rawColor = RegExp(r'Colors\.[a-zA-Z]+|Color\(0x[0-9a-fA-F]{8}\)');

/// The one literal that is theme invariant by definition.
const String _allowedLiteral = 'Colors.transparent';

/// fl_chart owns the styling of its own defaults (grid lines, tooltip
/// chrome), so a file that draws a chart is allowed to hand it raw colours.
const String _flChartImport = "package:fl_chart";

/// The palette itself is where literals live.
const String _palettePath = 'core/utils/app_colors.dart';

List<File> _dartFiles(Directory dir) {
  final out = <File>[];
  for (final entity in dir.listSync(recursive: true, followLinks: false)) {
    if (entity is File && entity.path.endsWith('.dart')) out.add(entity);
  }
  return out;
}

void main() {
  test('no raw colour literal outside app_colors.dart', () {
    final lib = Directory('lib');
    expect(lib.existsSync(), isTrue,
        reason: 'the test must run from the package root');

    final violations = <String>[];

    for (final file in _dartFiles(lib)) {
      final rel = file.path.replaceAll(r'\', '/');
      if (rel.endsWith(_palettePath)) continue;
      if (rel.contains('/l10n/')) continue;

      final source = file.readAsStringSync();
      if (source.contains(_flChartImport)) continue;

      final lines = source.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        for (final match in _rawColor.allMatches(line)) {
          // A match glued to a preceding identifier is a token accessor
          // (`context.appColors.primaryText`), not a raw `Colors.` literal.
          if (match.start > 0 &&
              RegExp(r'[A-Za-z0-9_]').hasMatch(line[match.start - 1])) {
            continue;
          }
          final token = match.group(0)!;
          if (token == _allowedLiteral) continue;
          violations.add('$rel:${i + 1}  $token  |  ${line.trim()}');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'use an AppColorTheme token instead of a raw colour literal:\n'
          '${violations.join('\n')}',
    );
  });

  test('the palette still owns the only raw colour literals', () {
    final palette = File('lib/core/utils/app_colors.dart');
    expect(palette.existsSync(), isTrue);

    final source = palette.readAsStringSync();
    expect(source.contains('Color(0x'), isTrue,
        reason: 'AppColor is the one place a literal belongs');
  });

  test('the surface tokens are never used as text ink', () {
    final lib = Directory('lib');
    expect(lib.existsSync(), isTrue,
        reason: 'the test must run from the package root');

    final violations = <String>[];

    for (final file in _dartFiles(lib)) {
      final rel = file.path.replaceAll(r'\', '/');
      final lines = file.readAsStringSync().split('\n');

      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        for (final match in _surfaceTokenInk.allMatches(line)) {
          final key = match.group(1)!;
          final before = line.substring(0, match.start);
          final opener = _nearestOpener(lines, i, before);
          if (_paintsText(key, opener)) {
            violations
                .add('$rel:${i + 1}  ${match.group(0)}  |  ${line.trim()}');
          }
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'use the matching *Text token (primaryText / dangerText / '
          'successText / warningText / dangerSoftText) for labels and icon '
          'foregrounds:\n'
          '${violations.join('\n')}',
    );
  });
}

/// Matches a colour key that points at one of the surface-only tokens.
final RegExp _surfaceTokenInk = RegExp(
  r'([A-Za-z_]*[Cc]olor)\s*:\s*(?:AppColor|appColors)\.(primaryColor1|danger|dangerSoft|success|warning)(?![A-Za-z0-9_])',
);

/// Keys whose value is label ink by definition.
const Set<String> _inkKeys = <String>{'textColor', 'iconEnabledColor'};

/// Widgets whose `color:` key paints text ink.
const List<String> _textOpeners = <String>[
  'TextStyle(',
  'Text(',
  'TextSpan(',
  'Icon(',
  'IconButton(',
  'SvgPicture(',
  'copyWith(',
  'ElevatedButton(',
  'MaterialButton(',
  'OutlinedButton(',
  'FilledButton(',
  'NormalButton(',
];

/// Widgets whose `color:` key paints a surface.
const List<String> _surfaceOpeners = <String>[
  'Border.all(',
  'BorderSide(',
  'BoxDecoration(',
  'BoxShadow(',
  'CircularProgressIndicator(',
  'Container(',
  'DecoratedBox(',
  'DropdownButton(',
  'LinearGradient(',
  'LinearProgressIndicator(',
  'SimpleAnimationProgressBar(',
];

/// The last widget opener that appears before the colour key.
String? _lastOpener(String source) {
  String? best;
  var bestIndex = -1;
  for (final opener in <String>[..._textOpeners, ..._surfaceOpeners]) {
    final index = source.lastIndexOf(opener);
    if (index > bestIndex) {
      bestIndex = index;
      best = opener;
    }
  }
  return best;
}

/// The widget that owns the colour key: the nearest opener on the same line,
/// otherwise the nearest one on a line above.
String? _nearestOpener(List<String> lines, int index, String before) {
  final sameLine = _lastOpener(before);
  if (sameLine != null) return sameLine;
  for (var k = index - 1; k >= 0 && k > index - 14; k--) {
    final found = _lastOpener(lines[k]);
    if (found != null) return found;
  }
  return null;
}

/// Whether this colour key paints text ink rather than a surface.
bool _paintsText(String key, String? opener) {
  if (_inkKeys.contains(key)) return true;
  if (key == 'foregroundColor') {
    return opener != 'SimpleAnimationProgressBar(';
  }
  if (key != 'color') return false;
  return opener != null && _textOpeners.contains(opener);
}
