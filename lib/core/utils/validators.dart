class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  // Bio validation
  static String? validateBio(String? value, {int maxLength = 150}) {
    if (value != null && value.length > maxLength) {
      return 'Bio must be less than $maxLength characters';
    }
    return null;
  }

  // Caption validation
  static String? validateCaption(String? value) {
    if (value == null || value.isEmpty) {
      return 'Caption is required';
    }

    if (value.length > 500) {
      return 'Caption must be less than 500 characters';
    }

    return null;
  }
}
