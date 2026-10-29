import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLogger.describe', () {
    const context = 'NutritionController.getNutritionValues';
    final error = Exception('token=abc123 diagnosis=diabetes');

    test('verbose output carries the context and the error text', () {
      final line = AppLogger.describe(context, error, verbose: true);

      expect(line, contains(context));
      expect(line, contains(error.toString()));
      expect(line, contains('token=abc123'));
    });

    test('non-verbose output carries the context and only the type', () {
      final line = AppLogger.describe(context, error, verbose: false);

      // `Exception(...)` is a factory returning `_Exception`.
      expect(line, '$context: ${error.runtimeType}');
      expect(line, isNot(contains('abc123')));
    });

    test('non-verbose output omits the secret and health data', () {
      final line = AppLogger.describe(context, error, verbose: false);

      expect(line, isNot(contains('token=abc123')));
      expect(line, isNot(contains('diagnosis=diabetes')));
      expect(line, isNot(contains('Exception:')));
    });

    test('non-verbose keeps the context for custom error types', () {
      final line = AppLogger.describe(
        'RiverAiService.request',
        const _UpstreamFailure('body={"secret":"leak"}'),
        verbose: false,
      );

      expect(line, 'RiverAiService.request: _UpstreamFailure');
      expect(line, isNot(contains('leak')));
    });
  });
}

class _UpstreamFailure implements Exception {
  const _UpstreamFailure(this.message);

  final String message;

  @override
  String toString() => '_UpstreamFailure: $message';
}
