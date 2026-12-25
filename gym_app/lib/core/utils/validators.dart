class Validators {
  static String? requiredField(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    return null;
  }
  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    if (!ok) return 'Enter a valid email address';
    return null;
  }
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    return null;
  }
  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required';
    final ok = RegExp(r'^[0-9+\-\s]{8,20}$').hasMatch(v.trim());
    if (!ok) return 'Enter a valid phone number';
    return null;
  }
  static String? positiveInt(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    final n = int.tryParse(v.trim());
    if (n == null || n <= 0) return '$label must be greater than 0';
    return null;
  }
  static String? nonNegativeMoney(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    final n = double.tryParse(v.trim());
    if (n == null || n < 0) return '$label must be 0 or more';
    return null;
  }
}
