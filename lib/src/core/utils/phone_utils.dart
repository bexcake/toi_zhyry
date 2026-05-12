String normalizeKzPhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('77') && digits.length == 11) {
    return digits;
  }
  if (digits.startsWith('8') && digits.length == 11) {
    return '7${digits.substring(1)}';
  }
  if (digits.length == 10) {
    return '7$digits';
  }
  return digits;
}
