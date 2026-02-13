/// Input validation helpers
class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) return 'Please enter a valid email';
    return null;
  }

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.isEmpty) return '$field is required';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain an uppercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain a number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? weight(String? value, {bool isKg = true}) {
    if (value == null || value.isEmpty) return 'Weight is required';
    final num? parsed = num.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (isKg) {
      if (parsed < 20 || parsed > 300) return 'Weight must be 20-300 kg';
    } else {
      if (parsed < 44 || parsed > 660) return 'Weight must be 44-660 lbs';
    }
    return null;
  }

  static String? heightCm(String? value) {
    if (value == null || value.isEmpty) return 'Height is required';
    final num? parsed = num.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed < 50 || parsed > 300) return 'Height must be 50-300 cm';
    return null;
  }

  static String? dateOfBirth(DateTime? value) {
    if (value == null) return 'Date of birth is required';
    final now = DateTime.now();
    if (value.isAfter(now)) return 'Date cannot be in the future';
    final age = now.year - value.year;
    if (age > 150) return 'Please enter a valid date';
    return null;
  }
}
