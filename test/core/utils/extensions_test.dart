/// Unit tests for date and string extensions.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:todo_app/core/utils/extensions.dart';

void main() {
  group('StringExtension', () {
    test('isBlank should return true for empty string', () {
      expect(''.isBlank, true);
    });

    test('isBlank should return true for whitespace-only string', () {
      expect('   '.isBlank, true);
    });

    test('isBlank should return false for non-empty string', () {
      expect('hello'.isBlank, false);
    });

    test('isNotBlank should return false for empty string', () {
      expect(''.isNotBlank, false);
    });

    test('isNotBlank should return true for non-empty string', () {
      expect('hello'.isNotBlank, true);
    });

    test('capitalize should capitalize first letter', () {
      expect('hello'.capitalize, 'Hello');
    });

    test('capitalize should handle empty string', () {
      expect(''.capitalize, '');
    });

    test('truncate should shorten long strings', () {
      expect('Hello World'.truncate(8), 'Hello...');
    });

    test('truncate should not modify short strings', () {
      expect('Hello'.truncate(10), 'Hello');
    });
  });

  group('DateTimeExtension', () {
    test('isToday should return true for today', () {
      expect(DateTime.now().isToday, true);
    });

    test('isToday should return false for yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(yesterday.isToday, false);
    });

    test('isTomorrow should return true for tomorrow', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(tomorrow.isTomorrow, true);
    });

    test('isPast should return true for past dates', () {
      final pastDate = DateTime.now().subtract(const Duration(days: 1));
      expect(pastDate.isPast, true);
    });

    test('isPast should return false for future dates', () {
      final futureDate = DateTime.now().add(const Duration(days: 1));
      expect(futureDate.isPast, false);
    });

    test('formattedDate should format correctly', () {
      final date = DateTime(2026, 1, 8);
      expect(date.formattedDate, 'Jan 8, 2026');
    });

    test('relativeDate should return Today for today', () {
      expect(DateTime.now().relativeDate, 'Today');
    });

    test('relativeDate should return Tomorrow for tomorrow', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(tomorrow.relativeDate, 'Tomorrow');
    });

    test('relativeDate should return Yesterday for yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(yesterday.relativeDate, 'Yesterday');
    });
  });

  group('NullableExtension', () {
    test('orElse should return value when not null', () {
      const String? value = 'hello';
      expect(value.orElse(() => 'default'), 'hello');
    });

    test('orElse should return fallback when null', () {
      const String? value = null;
      expect(value.orElse(() => 'default'), 'default');
    });
  });
}
