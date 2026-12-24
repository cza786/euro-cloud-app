/// Pure-Dart IBAN normalization, structural validation, and MOD-97 check.
abstract final class IbanValidator {
  static const Map<String, int> countryLengths = {
    'TR': 26,
    'AE': 23,
    'DE': 22,
    'GB': 22,
    'SA': 24,
    'FR': 27,
    'NL': 18,
    'BE': 16,
    'IT': 27,
    'ES': 24,
  };

  static String normalize(String input) =>
      input.replaceAll(RegExp(r'\s+'), '').toUpperCase();

  static String formatGrouped(String input) {
    final clean = normalize(input);
    final buf = StringBuffer();
    for (var i = 0; i < clean.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(clean[i]);
    }
    return buf.toString();
  }

  static String? validate(String input) {
    final clean = normalize(input);
    if (clean.isEmpty) return 'IBAN is required.';
    if (!RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{11,30}$').hasMatch(clean)) {
      return 'Invalid IBAN format (must start with 2-letter country + 2 digits).';
    }
    final cc = clean.substring(0, 2);
    final expectedLen = countryLengths[cc];
    if (expectedLen != null && clean.length != expectedLen) {
      return '$cc IBAN must be exactly $expectedLen characters (got ${clean.length}).';
    }
    // ISO 13616 MOD-97-10 verification
    final rearranged = '${clean.substring(4)}${clean.substring(0, 4)}';
    var remainder = 0;
    for (var i = 0; i < rearranged.length; i++) {
      final code = rearranged.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        remainder = (remainder * 10 + (code - 48)) % 97;
      } else if (code >= 65 && code <= 90) {
        final val = code - 55;
        remainder = (remainder * 10 + (val ~/ 10)) % 97;
        remainder = (remainder * 10 + (val % 10)) % 97;
      }
    }
    if (remainder != 1) {
      return 'IBAN checksum (MOD-97) did not verify.';
    }
    return null;
  }
}
