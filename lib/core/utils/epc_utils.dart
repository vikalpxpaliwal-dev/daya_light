/// Utilities for normalizing, validating, and deduplicating UHF EPC hex values.
class EpcUtils {
  EpcUtils._();

  static final RegExp _whitespaceRegex = RegExp(r'\s+');
  static final RegExp _hexRegex = RegExp(r'^[0-9A-F]+$');

  /// Removes whitespace and converts EPC to uppercase.
  static String normalize(String raw) {
    return raw.replaceAll(_whitespaceRegex, '').toUpperCase();
  }

  /// Returns true when the normalized EPC is a non-empty hexadecimal string
  /// with even length.
  static bool isValid(String raw) {
    final normalized = normalize(raw);
    if (normalized.isEmpty || normalized.length.isOdd) return false;
    return _hexRegex.hasMatch(normalized);
  }

  /// Normalizes and returns unique valid EPC strings preserving discovery order.
  static List<String> deduplicate(Iterable<String> rawEpcs) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in rawEpcs) {
      final normalized = normalize(raw);
      if (isValid(normalized) && seen.add(normalized)) {
        result.add(normalized);
      }
    }
    return result;
  }
}
