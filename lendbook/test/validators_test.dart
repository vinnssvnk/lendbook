import 'package:flutter_test/flutter_test.dart';
import 'package:lendbook/core/utils/formatters.dart';
import 'package:lendbook/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email приймає правильну адресу', () {
      expect(Validators.email('user@example.com'), isNull);
    });

    test('email відхиляє порожнє та некоректне значення', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('user@'), isNotNull);
    });

    test('newPassword вимагає 8 символів, літери та цифри', () {
      expect(Validators.newPassword('abc1'), isNotNull);
      expect(Validators.newPassword('abcdefgh'), isNotNull);
      expect(Validators.newPassword('abcdefg1'), isNull);
    });

    test('confirmPassword перевіряє збіг паролів', () {
      expect(Validators.confirmPassword('abcdefg1', 'abcdefg1'), isNull);
      expect(Validators.confirmPassword('abcdefg2', 'abcdefg1'), isNotNull);
    });
  });

  group('Formatters', () {
    test('formatDate повертає дату у форматі дд.мм.рррр', () {
      expect(formatDate(DateTime(2026, 1, 5)), '05.01.2026');
    });

    test('pluralDays обирає правильну форму слова', () {
      expect(pluralDays(1), 'день');
      expect(pluralDays(3), 'дні');
      expect(pluralDays(11), 'днів');
    });
  });
}