import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static void error(String context, Object error) {
    debugPrint(describe(context, error, verbose: !kReleaseMode));
  }

  /// Builds the log line for [error].
  ///
  /// Release builds log only the runtime type: exception messages can carry
  /// upstream response bodies, user content, or tokens that must not reach
  /// device logs or diagnostic captures.
  @visibleForTesting
  static String describe(
    String context,
    Object error, {
    required bool verbose,
  }) {
    return verbose ? '$context: $error' : '$context: ${error.runtimeType}';
  }
}
