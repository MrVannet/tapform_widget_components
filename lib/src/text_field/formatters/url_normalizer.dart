// URL helpers. Internal.

final RegExp _scheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');

/// Whether [text] starts with a URI scheme such as `https:` or `mailto:`.
///
/// A host followed by a port (`example.com:8080`, `localhost:3000`) is not
/// a scheme.
bool hasUrlScheme(String text) {
  final match = _scheme.firstMatch(text);
  if (match == null) return false;
  final rest = text.substring(match.end);
  if (rest.startsWith('//')) return true;
  return rest.isEmpty || !RegExp(r'^[0-9]').hasMatch(rest);
}

/// Trims [text] and prefixes `https://` when it has no scheme.
///
/// Empty text and text that already has a scheme (such as `http:`,
/// `mailto:` or `ftp:`) are returned trimmed and otherwise unchanged.
String normalizeUrl(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty || hasUrlScheme(trimmed)) return trimmed;
  return 'https://$trimmed';
}
