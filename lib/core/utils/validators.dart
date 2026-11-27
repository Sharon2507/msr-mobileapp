class Validators {
 static String? required(String? v, [String label='This field']) => (v == null || v.trim().isEmpty) ? '$label is required' : null;
 static String? email(String? v) { if (v == null || v.trim().isEmpty) return 'Email is required'; return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? null : 'Enter a valid email'; }
 static String? mobile(String? v) => (v != null && RegExp(r'^[6-9][0-9]{9}$').hasMatch(v)) ? null : 'Enter a valid 10-digit mobile number';
 static String? password(String? v) => (v != null && v.length >= 6) ? null : 'Password must contain at least 6 characters';
}
