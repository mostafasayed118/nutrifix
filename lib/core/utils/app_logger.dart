import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static void error(String context, Object error) {
    if (kDebugMode) {
      debugPrint('$context: $error');
    }
  }
}
