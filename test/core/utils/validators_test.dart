/// Unit tests for validators.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:todo_app/core/utils/validators.dart';

void main() {
  group('TodoValidators', () {
    group('validateTitle', () {
      test('should return invalid for null title', () {
        final result = TodoValidators.validateTitle(null);
        expect(result.isValid, false);
        expect(result.errorMessage, 'Title is required');
      });

      test('should return invalid for empty title', () {
        final result = TodoValidators.validateTitle('');
        expect(result.isValid, false);
        expect(result.errorMessage, 'Title is required');
      });

      test('should return invalid for whitespace-only title', () {
        final result = TodoValidators.validateTitle('   ');
        expect(result.isValid, false);
        expect(result.errorMessage, 'Title is required');
      });

      test('should return valid for normal title', () {
        final result = TodoValidators.validateTitle('Buy groceries');
        expect(result.isValid, true);
        expect(result.errorMessage, null);
      });

      test('should return invalid for title exceeding max length', () {
        final longTitle = 'a' * 101;
        final result = TodoValidators.validateTitle(longTitle);
        expect(result.isValid, false);
        expect(result.errorMessage, contains('less than 100'));
      });

      test('should return valid for title at max length', () {
        final maxTitle = 'a' * 100;
        final result = TodoValidators.validateTitle(maxTitle);
        expect(result.isValid, true);
      });
    });

    group('validateDescription', () {
      test('should return valid for null description', () {
        final result = TodoValidators.validateDescription(null);
        expect(result.isValid, true);
      });

      test('should return valid for empty description', () {
        final result = TodoValidators.validateDescription('');
        expect(result.isValid, true);
      });

      test('should return valid for normal description', () {
        final result = TodoValidators.validateDescription('This is a description');
        expect(result.isValid, true);
      });

      test('should return invalid for description exceeding max length', () {
        final longDescription = 'a' * 501;
        final result = TodoValidators.validateDescription(longDescription);
        expect(result.isValid, false);
        expect(result.errorMessage, contains('less than 500'));
      });
    });
  });

  group('InputSanitizer', () {
    test('should trim whitespace', () {
      final result = InputSanitizer.sanitize('  hello  ');
      expect(result, 'hello');
    });

    test('should remove control characters', () {
      final result = InputSanitizer.sanitize('hello\x00world');
      expect(result, 'helloworld');
    });

    test('should escape HTML entities for storage', () {
      final result = InputSanitizer.sanitizeForStorage('<script>alert("xss")</script>');
      expect(result, '&lt;script&gt;alert(&quot;xss&quot;)&lt;/script&gt;');
    });
  });
}
