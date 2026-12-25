// lib/utils/validators.dart

class Validators {
  // Name: only alphabets, no spaces/numbers
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    final regex = RegExp(r'^[a-zA-Z\s]+$');
    if (!regex.hasMatch(value.trim())) return 'Only alphabets allowed';
    if (value.trim().length < 2) return 'Name too short';
    return null;
  }

  // PRN: must be numeric, exactly 8 digits
  static String? validatePRN(String? value) {
    if (value == null || value.trim().isEmpty) return 'PRN is required';
    final regex = RegExp(r'^\d{8}$');
    if (!regex.hasMatch(value.trim())) return 'PRN must be exactly 8 digits';
    return null;
  }

  // Mobile: exactly 10 digits
  static String? validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile number is required';
    final regex = RegExp(r'^\d{10}$');
    if (!regex.hasMatch(value.trim())) return 'Enter valid 10-digit mobile number';
    return null;
  }

  // College email: must end with @vit.edu, only lowercase allowed
  static String? validateCollegeEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'College email is required';
    final email = value.trim().toLowerCase();

    // Must end with @vit.edu
    if (!email.endsWith('@vit.edu')) return 'Must be a valid @vit.edu email';

    // Full email validation
    final regex = RegExp(r'^[a-z0-9]+(\.[a-z0-9]+)*@vit\.edu$');
    if (!regex.hasMatch(email)) return 'Invalid college email format';

    return null;
  }

  // Password: min 8 chars, 1 uppercase, 1 number, 1 special char
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!value.contains(RegExp(r'[A-Z]'))) return 'Must contain at least 1 uppercase letter';
    if (!value.contains(RegExp(r'[0-9]'))) return 'Must contain at least 1 number';
    if (!value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'Must contain at least 1 special character';
    }
    return null;
  }

  // Confirm password
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  // OTP: 6 digits
  static String? validateOTP(String? value) {
    if (value == null || value.trim().isEmpty) return 'OTP is required';
    final regex = RegExp(r'^\d{6}$');
    if (!regex.hasMatch(value.trim())) return 'OTP must be 6 digits';
    return null;
  }

  // Branch selection
  static String? validateBranch(String? value) {
    if (value == null || value.isEmpty) return 'Please select your branch';
    return null;
  }

  // Year selection
  static String? validateYear(String? value) {
    if (value == null || value.isEmpty) return 'Please select your year';
    return null;
  }
}
