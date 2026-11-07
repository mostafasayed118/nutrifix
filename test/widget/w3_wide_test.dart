import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('W3 wide layouts', () {
    test('home/profile/tracker bodies use CenteredContent', () {
      for (final path in [
        'lib/view/home/home_view.dart',
        'lib/view/profile/profile_view.dart',
        'lib/view/workout_tracker/workout_tracker_view.dart',
      ]) {
        final src = File(path).readAsStringSync();
        expect(src.contains('CenteredContent'), isTrue,
            reason: '$path must wrap body in CenteredContent');
      }
    });
  });
}
