/// Pure validation helpers for customer registration.
class CustomerRegistrationValidator {
  CustomerRegistrationValidator._();

  static String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Full name is required.';
    }
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length < 2 || parts.length > 3) {
      return 'Enter your first and last name (optional middle name).';
    }
    final validName = RegExp(r"^[A-Za-z]+(?:[-'][A-Za-z]+)*$");
    if (parts.any((part) => !validName.hasMatch(part))) {
      return 'Full name should use letters only (hyphens and apostrophes allowed).';
    }
    return null;
  }

  static String? validateUsername(String? value) {
    final username = value?.trim() ?? '';
    if (username.isEmpty) {
      return 'Username is required.';
    }
    if (username.length < 3) {
      return 'Username must be at least 3 characters.';
    }
    if (username.contains(' ')) {
      return 'Username cannot contain spaces.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email address is required.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return 'Phone number is required.';
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Please enter a valid phone number.';
    }
    return null;
  }

  static bool hasMinPasswordLength(String password) => password.length >= 8;

  static bool hasLettersAndNumbers(String password) =>
      RegExp(r'[A-Za-z]').hasMatch(password) &&
      RegExp(r'[0-9]').hasMatch(password);

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (!hasMinPasswordLength(password)) {
      return 'Password must be at least 8 characters long.';
    }
    if (!hasLettersAndNumbers(password)) {
      return 'Password must contain both letters and numbers.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Collects all registration validation errors at once.
  static List<String> validateAll({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required bool acceptTerms,
  }) {
    final errors = <String>[];
    void addIfInvalid(String? err) {
      if (err != null && err.isNotEmpty) errors.add(err);
    }

    addIfInvalid(validateName(name));
    addIfInvalid(validateUsername(username));
    addIfInvalid(validateEmail(email));
    addIfInvalid(validatePhone(phone));
    addIfInvalid(validatePassword(password));
    addIfInvalid(validateConfirmPassword(confirmPassword, password));
    if (!acceptTerms) {
      errors.add('Please agree to the Terms of Service & Privacy Policy.');
    }
    return errors;
  }
}
