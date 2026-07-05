class AuthValidators {
  AuthValidators._();

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? mpin(String? value) {
    if (value == null || value.isEmpty) {
      return 'MPIN is required';
    }
    if (value.length != 4) {
      return 'MPIN must be 4 digits';
    }
    if (!RegExp(r'^\d{4}$').hasMatch(value)) {
      return 'MPIN must contain only digits';
    }
    return null;
  }

  static String? confirmMpin(String? value, String original) {
    final mpinError = mpin(value);
    if (mpinError != null) return mpinError;
    if (value != original) {
      return 'MPIN does not match';
    }
    return null;
  }
}
