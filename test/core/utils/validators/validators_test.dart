import 'package:fitness_workout_app_1/core/utils/validators/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextValidator.validateEmptyText', () {
    test('returns required message for null and empty', () {
      expect(
          TextValidator.validateEmptyText(null, 'Email'), 'Email is required');
      expect(TextValidator.validateEmptyText('', 'Email'), 'Email is required');
    });

    test('uses the provided field name', () {
      expect(TextValidator.validateEmptyText(null, 'Username'),
          'Username is required');
    });

    test('accepts a space and non-empty values', () {
      expect(TextValidator.validateEmptyText(' ', 'Email'), isNull);
      expect(TextValidator.validateEmptyText('value', 'Email'), isNull);
    });
  });

  group('TextValidator.validateEmail', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateEmail(null), 'Email is required');
      expect(TextValidator.validateEmail(''), 'Email is required');
    });

    test('accepts valid addresses', () {
      expect(TextValidator.validateEmail('a@b.com'), isNull);
      expect(
        TextValidator.validateEmail('user.name+tag@example.co.uk'),
        isNull,
      );
    });

    test('rejects invalid addresses', () {
      expect(
          TextValidator.validateEmail('plainaddress'), 'Invalid Email Address');
      expect(
          TextValidator.validateEmail('@missing.com'), 'Invalid Email Address');
      expect(TextValidator.validateEmail('a@b'), 'Invalid Email Address');
    });

    test('rejects trailing junk after the domain', () {
      expect(
        TextValidator.validateEmail('a@b.com x'),
        'Invalid Email Address',
      );
    });
  });

  group('TextValidator.validatePassword', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validatePassword(null), 'Password is required');
      expect(TextValidator.validatePassword(''), 'Password is required');
    });

    test('enforces minimum length', () {
      expect(TextValidator.validatePassword('Ab1!x'),
          'Password must be at least 6 characters');
    });

    test('requires an uppercase letter', () {
      expect(TextValidator.validatePassword('abcdef1!'),
          'Password must contain at least one uppercase letter');
    });

    test('requires a lowercase letter', () {
      expect(TextValidator.validatePassword('ABCDEF1!'),
          'Password must contain at least one lowercase letter');
    });

    test('requires a number', () {
      expect(TextValidator.validatePassword('Abcdefg!'),
          'Password must contain at least one number');
    });

    test('requires a special character', () {
      expect(TextValidator.validatePassword('Abcdefg1'),
          'Password must contain at least one special character');
    });

    test('accepts a fully valid password', () {
      expect(TextValidator.validatePassword('Abcdef1!'), isNull);
    });
  });

  group('TextValidator.validatecomfirmPassword', () {
    test('returns required message for null and empty', () {
      expect(
        TextValidator.validatecomfirmPassword(null, 'Abcdef1!'),
        'Password is required',
      );
      expect(
        TextValidator.validatecomfirmPassword('', 'Abcdef1!'),
        'Password is required',
      );
    });

    test('enforces the password rules', () {
      expect(
        TextValidator.validatecomfirmPassword('Ab1!x', 'Abcdef1!'),
        'Password must be at least 6 characters',
      );
      expect(
        TextValidator.validatecomfirmPassword('abcdef1!', 'Abcdef1!'),
        'Password must contain at least one uppercase letter',
      );
      expect(
        TextValidator.validatecomfirmPassword('ABCDEF1!', 'Abcdef1!'),
        'Password must contain at least one lowercase letter',
      );
      expect(
        TextValidator.validatecomfirmPassword('Abcdefg!', 'Abcdef1!'),
        'Password must contain at least one number',
      );
      expect(
        TextValidator.validatecomfirmPassword('Abcdefg1', 'Abcdef1!'),
        'Password must contain at least one special character',
      );
    });

    test('rejects a mismatch', () {
      expect(
        TextValidator.validatecomfirmPassword('Abcdef2!', 'Abcdef1!'),
        'Password does not match',
      );
    });

    test('accepts a match', () {
      expect(
        TextValidator.validatecomfirmPassword('Abcdef1!', 'Abcdef1!'),
        isNull,
      );
    });
  });

  group('TextValidator.validatePhoneNumber', () {
    test('returns required message for null and empty', () {
      expect(
          TextValidator.validatePhoneNumber(null), 'Phone number is required');
      expect(TextValidator.validatePhoneNumber(''), 'Phone number is required');
    });

    test('enforces the minimum length', () {
      expect(TextValidator.validatePhoneNumber('1234567890'),
          'Phone number must be at least 11 characters');
    });

    test('accepts 11 and 12 characters', () {
      expect(TextValidator.validatePhoneNumber('12345678901'), isNull);
      expect(TextValidator.validatePhoneNumber('123456789012'), isNull);
    });

    test('rejects more than 12 characters', () {
      expect(TextValidator.validatePhoneNumber('1234567890123'),
          'Phone number must be at most 11 characters');
    });

    test('rejects letters in the phone number', () {
      expect(TextValidator.validatePhoneNumber('abc123'), isNotNull);
      expect(TextValidator.validatePhoneNumber('abcdefghijk'), isNotNull);
    });
  });

  group('TextValidator.validateName', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateName(null), 'Name is required');
      expect(TextValidator.validateName(''), 'Name is required');
    });

    test('enforces the minimum length', () {
      expect(TextValidator.validateName('ab'),
          'Name must be at least 3 characters');
    });

    test('accepts three characters', () {
      expect(TextValidator.validateName('abc'), isNull);
    });
  });

  group('TextValidator.validateAge', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateAge(null), 'Age is required');
      expect(TextValidator.validateAge(''), 'Age is required');
    });

    test('rejects non-numeric input', () {
      expect(TextValidator.validateAge('abc'), 'Age must be a number');
    });

    test('enforces the minimum age', () {
      expect(TextValidator.validateAge('15'), 'Age must be at least 16 years');
    });

    test('accepts 16', () {
      expect(TextValidator.validateAge('16'), isNull);
    });
  });

  group('TextValidator.validateHeight', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateHeight(null), 'Height is required');
      expect(TextValidator.validateHeight(''), 'Height is required');
    });

    test('rejects non-numeric input', () {
      expect(TextValidator.validateHeight('abc'), 'Height must be a number');
    });

    test('enforces the minimum height', () {
      expect(
          TextValidator.validateHeight('49'), 'Height must be at least 50 cm');
    });

    test('accepts the lower and upper bounds', () {
      expect(TextValidator.validateHeight('50'), isNull);
      expect(TextValidator.validateHeight('250'), isNull);
    });

    test('enforces the maximum height', () {
      expect(
          TextValidator.validateHeight('251'), 'Height must be at most 250 cm');
    });
  });

  group('TextValidator.validateWeight', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateWeight(null), 'Weight is required');
      expect(TextValidator.validateWeight(''), 'Weight is required');
    });

    test('rejects non-numeric input', () {
      expect(TextValidator.validateWeight('abc'), 'Weight must be a number');
    });

    test('accepts a numeric weight', () {
      expect(TextValidator.validateWeight('70'), isNull);
    });

    test('rejects zero and negative weights', () {
      expect(TextValidator.validateWeight('0'), isNotNull);
      expect(TextValidator.validateWeight('-5'), isNotNull);
    });
  });

  group('TextValidator.validateDose', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateDose(null), 'Dose is required');
      expect(TextValidator.validateDose(''), 'Dose is required');
    });

    test('rejects non-numeric input', () {
      expect(TextValidator.validateDose('abc'), 'Dose must be a number');
    });

    test('enforces the minimum dose', () {
      expect(TextValidator.validateDose('0'), 'Dose must be at least 1');
    });

    test('accepts the bounds', () {
      expect(TextValidator.validateDose('1'), isNull);
      expect(TextValidator.validateDose('10'), isNull);
    });

    test('enforces the maximum dose', () {
      expect(TextValidator.validateDose('11'), 'Dose must be at most 10');
    });
  });

  group('TextValidator.validateDate', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateDate(null), 'Date is required');
      expect(TextValidator.validateDate(''), 'Date is required');
    });

    test('rejects non-numeric input', () {
      expect(TextValidator.validateDate('abc'), 'Date must be a number');
    });

    test('accepts numeric input', () {
      expect(TextValidator.validateDate('2024'), isNull);
    });
  });

  group('TextValidator.validateCountry', () {
    test('returns required message for null and empty', () {
      expect(TextValidator.validateCountry(null), 'Country is required');
      expect(TextValidator.validateCountry(''), 'Country is required');
    });

    test('enforces the minimum length', () {
      expect(TextValidator.validateCountry('US'),
          'Country must be at least 3 characters');
    });

    test('accepts three characters', () {
      expect(TextValidator.validateCountry('USA'), isNull);
    });
  });
}
