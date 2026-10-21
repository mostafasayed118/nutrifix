import 'package:fitness_workout_app_1/view/home/dashboard_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardStats.bmiFor', () {
    test('returns one-decimal BMI for valid height and weight', () {
      expect(DashboardStats.bmiFor(180, 65), 20.1);
    });

    test('returns null when height or weight is missing', () {
      expect(DashboardStats.bmiFor(null, 65), isNull);
      expect(DashboardStats.bmiFor(180, null), isNull);
    });

    test('returns null for zero or negative values', () {
      expect(DashboardStats.bmiFor(0, 65), isNull);
      expect(DashboardStats.bmiFor(180, 0), isNull);
      expect(DashboardStats.bmiFor(-180, 65), isNull);
      expect(DashboardStats.bmiFor(180, -65), isNull);
    });
  });

  group('DashboardStats.remaining', () {
    test('subtracts consumed calories from the goal', () {
      expect(DashboardStats.remaining(760, 2000), 1240);
    });

    test('clamps at zero when the goal is reached or exceeded', () {
      expect(DashboardStats.remaining(2000, 2000), 0);
      expect(DashboardStats.remaining(2500, 2000), 0);
    });
  });

  group('DashboardStats.displayNameFor', () {
    test('prefers a trimmed profile name', () {
      expect(
        DashboardStats.displayNameFor(
          fullName: '  Mustafa Sayed ',
          email: 'mustafa@nutrifix.app',
        ),
        'Mustafa Sayed',
      );
    });

    test('falls back to the email prefix', () {
      expect(
        DashboardStats.displayNameFor(
          fullName: '   ',
          email: 'mustafa@nutrifix.app',
        ),
        'mustafa',
      );
    });

    test('falls back to Guest without a name or email', () {
      expect(DashboardStats.displayNameFor(), 'Guest');
      expect(DashboardStats.displayNameFor(fullName: '', email: 'invalid'),
          'Guest');
    });
  });
}
