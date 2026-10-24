import 'dart:io';

/// Fails CI when line coverage drops below the requested minimum.
void main(List<String> arguments) {
  final minimum = arguments.isEmpty ? 58.0 : double.parse(arguments.first);
  final report = File('coverage/lcov.info');
  if (!report.existsSync()) {
    stderr
        .writeln('coverage/lcov.info is missing; run flutter test --coverage');
    exit(2);
  }

  var found = 0;
  var hit = 0;
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('LF:')) {
      found += int.parse(line.substring(3));
    } else if (line.startsWith('LH:')) {
      hit += int.parse(line.substring(3));
    }
  }

  final percent = found == 0 ? 0.0 : 100 * hit / found;
  stdout.writeln(
    'Line coverage: ${percent.toStringAsFixed(2)}% '
    '($hit/$found), minimum ${minimum.toStringAsFixed(2)}%',
  );
  if (percent < minimum) {
    exit(1);
  }
}
