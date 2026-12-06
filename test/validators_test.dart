import 'package:board_game_catalog/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.name', () {
    test('null повертає помилку', () {
      expect(Validators.name(null), 'Enter your name');
    });

    test('порожній рядок і пробіли повертають помилку', () {
      expect(Validators.name(''), 'Enter your name');
      expect(Validators.name('   '), 'Enter your name');
    });

    test('один символ занадто короткий', () {
      expect(Validators.name('A'), 'Name is too short');
    });

    test('коректне імʼя проходить', () {
      expect(Validators.name('Anna'), isNull);
      expect(Validators.name('  Bo  '), isNull);
    });
  });

  group('Validators.email', () {
    test('порожнє значення повертає помилку', () {
      expect(Validators.email(null), 'Enter your email');
      expect(Validators.email(''), 'Enter your email');
    });

    test('некоректні адреси відхиляються', () {
      expect(Validators.email('abc'), 'Enter a valid email');
      expect(Validators.email('abc@'), 'Enter a valid email');
      expect(Validators.email('abc@site'), 'Enter a valid email');
      expect(Validators.email('@site.com'), 'Enter a valid email');
    });

    test('коректні адреси проходять', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('first.last+tag@mail.co.uk'), isNull);
    });

    test('пробіли по краях ігноруються', () {
      expect(Validators.email('  user@example.com  '), isNull);
    });
  });

  group('Validators.password', () {
    test('порожній пароль повертає помилку', () {
      expect(Validators.password(null), 'Enter your password');
      expect(Validators.password(''), 'Enter your password');
    });

    test('коротший за 6 символів відхиляється', () {
      expect(Validators.password('12345'), 'Minimum 6 characters');
    });

    test('6 символів і більше проходять', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('strongPassword1'), isNull);
    });
  });

  group('Validators.confirm', () {
    test('порожнє підтвердження повертає помилку', () {
      final validator = Validators.confirm(() => 'secret1');
      expect(validator(null), 'Confirm your password');
      expect(validator(''), 'Confirm your password');
    });

    test('різні паролі повертають помилку', () {
      final validator = Validators.confirm(() => 'secret1');
      expect(validator('secret2'), 'Passwords do not match');
    });

    test('однакові паролі проходять', () {
      final validator = Validators.confirm(() => 'secret1');
      expect(validator('secret1'), isNull);
    });

    test('порівнює з актуальним значенням original()', () {
      var current = 'first';
      final validator = Validators.confirm(() => current);
      expect(validator('first'), isNull);
      current = 'second';
      expect(validator('first'), 'Passwords do not match');
    });
  });
}