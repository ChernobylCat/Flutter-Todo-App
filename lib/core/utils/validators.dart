/// Validation utilities for user input.
library;

/// Result of a validation check.
class ValidationResult {
  const ValidationResult._(this.isValid, this.errorMessage);

  /// Creates a valid result.
  const ValidationResult.valid() : this._(true, null);

  /// Creates an invalid result with an error message.
  const ValidationResult.invalid(String message) : this._(false, message);

  /// Whether the validation passed.
  final bool isValid;

  /// Error message if validation failed.
  final String? errorMessage;
}

/// Validators for todo fields.
class TodoValidators {
  TodoValidators._();

  /// Maximum length for todo title.
  static const int maxTitleLength = 100;

  /// Maximum length for todo description.
  static const int maxDescriptionLength = 500;

  /// Validates the todo title.
  ///
  /// Returns a [ValidationResult] indicating if the title is valid.
  static ValidationResult validateTitle(String? title) {
    if (title == null || title.trim().isEmpty) {
      return const ValidationResult.invalid('Title is required');
    }
    if (title.length > maxTitleLength) {
      return ValidationResult.invalid(
        'Title must be less than $maxTitleLength characters',
      );
    }
    return const ValidationResult.valid();
  }

  /// Validates the todo description.
  ///
  /// Returns a [ValidationResult] indicating if the description is valid.
  static ValidationResult validateDescription(String? description) {
    if (description == null) return const ValidationResult.valid();
    if (description.length > maxDescriptionLength) {
      return ValidationResult.invalid(
        'Description must be less than $maxDescriptionLength characters',
      );
    }
    return const ValidationResult.valid();
  }

  /// Returns a form field validator function for the title.
  static String? Function(String?) get titleValidator =>
      (value) => validateTitle(value).errorMessage;

  /// Returns a form field validator function for the description.
  static String? Function(String?) get descriptionValidator =>
      (value) => validateDescription(value).errorMessage;
}

/// General input sanitization utilities.
class InputSanitizer {
  InputSanitizer._();

  /// Sanitizes a string by trimming whitespace and removing control characters.
  static String sanitize(String input) {
    // Remove control characters and trim
    return input.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
  }

  /// Sanitizes and normalizes a string for storage.
  static String sanitizeForStorage(String input) {
    // Basic XSS prevention by escaping HTML entities
    return sanitize(input)
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;');
  }
}
