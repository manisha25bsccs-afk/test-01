// Pure validation helpers shared by login, registration and profile forms.
// Kept separate from widgets so rules can be unit-tested offline.

final RegExp _emailPattern = RegExp(r'^[\w\.\-]+@[\w\.\-]+\.[A-Za-z]{2,}$');
final RegExp _phonePattern = RegExp(r'^[+\d][\d\s\-()]{6,17}$');

String? validateName(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Please enter your full name.';
  if (text.length < 2) return 'Name must be at least 2 characters.';
  return null;
}

String? validateEmail(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Please enter your email address.';
  if (!_emailPattern.hasMatch(text)) return 'Enter a valid email address.';
  return null;
}

String? validatePhone(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Please enter your phone number.';
  if (!_phonePattern.hasMatch(text) ||
      text.replaceAll(RegExp(r'\D'), '').length < 7) {
    return 'Enter a valid phone number.';
  }
  return null;
}

String? validatePassword(String? value) {
  final text = value ?? '';
  if (text.isEmpty) return 'Please enter a password.';
  if (text.length < 6) return 'Password must be at least 6 characters.';
  return null;
}

String? validateConfirmPassword(String? password, String? confirm) {
  if ((confirm ?? '').isEmpty) return 'Please confirm your password.';
  if (password != confirm) return 'Passwords do not match.';
  return null;
}

/// Derives a friendly display name from an email when signing in.
String displayNameFromEmail(String email) {
  final local = email.trim().split('@').first;
  final parts = local.split(RegExp(r'[._\-]+')).where((s) => s.isNotEmpty);
  if (parts.isEmpty) return 'Pet lover';
  return parts
      .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
      .join(' ');
}
