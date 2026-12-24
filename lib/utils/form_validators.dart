/// Shared form field validators for phone numbers, email addresses, and required inputs.
class FormValidators {
  FormValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  /// Validates a phone number (10–15 digits after stripping spaces, hyphens, parentheses, and leading +).
  static String? phone(String? value, {bool required = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Phone number is required' : null;
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (!RegExp(r'^\d{10,15}$').hasMatch(digitsOnly)) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  /// Validates an email address. Optional by default.
  static String? email(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Email address is required' : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }
}
