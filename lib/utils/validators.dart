// Client-side form validators. Each returns `null` when valid, or a short
// human-readable message when invalid — the shape `TextFormField.validator`
// expects.

final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

String? emailError(String? value) {
  final v = (value ?? '').trim();
  if (v.isEmpty) return 'Email is required';
  if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email';
  return null;
}

String? passwordError(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Password is required';
  if (v.length < 6) return 'Password must be at least 6 characters';
  return null;
}

String? confirmPasswordError(String? password, String? confirm) {
  final c = confirm ?? '';
  if (c.isEmpty) return 'Please confirm your password';
  if (c != (password ?? '')) return 'Passwords do not match';
  return null;
}
