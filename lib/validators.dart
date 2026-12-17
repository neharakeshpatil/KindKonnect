/// Small shared input checks used by the registration screens.

bool isValidEmail(String input) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(input.trim());
}

/// Returns the 10-digit Indian mobile number (spaces, dashes and a +91
/// prefix are allowed in the input), or null if it is not valid.
String? normalizePhone(String input) {
  var digits = input.replaceAll(RegExp(r'[\s\-]'), '');
  if (digits.startsWith('+91')) digits = digits.substring(3);
  return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? digits : null;
}

/// Indian PIN code: 6 digits, not starting with 0.
bool isValidPincode(String input) {
  return RegExp(r'^[1-9]\d{5}$').hasMatch(input.trim());
}