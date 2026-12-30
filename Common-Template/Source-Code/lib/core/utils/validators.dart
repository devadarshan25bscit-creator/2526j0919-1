/// Reusable input validators for forms and authentication across Formly.
abstract final class Validators {
  static String? requiredText(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int min, {
    String fieldName = 'This field',
  }) {
    final requiredError = requiredText(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < min) {
      return '$fieldName must be at least $min characters.';
    }
    return null;
  }

  static String? positiveInteger(
    String? value, {
    String fieldName = 'Value',
  }) {
    final requiredError = requiredText(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;
    final parsed = int.tryParse(value!.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid number greater than 0.';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredText(value, fieldName: 'Email');
    if (requiredError != null) return requiredError;
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? strongPassword(String? value) {
    final requiredError = requiredText(value, fieldName: 'Password');
    if (requiredError != null) return requiredError;
    final text = value!;
    if (text.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (!RegExp('[A-Za-z]').hasMatch(text) || !RegExp(r'\d').hasMatch(text)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final requiredError = requiredText(value, fieldName: 'Confirm password');
    if (requiredError != null) return requiredError;
    if (value != original) {
      return 'Passwords do not match.';
    }
    return null;
  }
}
