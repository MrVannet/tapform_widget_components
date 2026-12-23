/// Thrown when a JSON style document cannot be parsed.
///
/// Parsing is strict and stops at the first problem. [path] points at the
/// offending value using `$` for the document root, for example
/// `$.customButtonVariants.danger.backgroundColor`. Nothing from an invalid
/// document is applied.
///
/// This is a [FormatException], so callers may catch either type.
class TapformStyleFormatException extends FormatException {
  /// Creates an exception for the value at [path] with a human-readable
  /// [message] describing the problem.
  const TapformStyleFormatException(this.path, String message) : super(message);

  /// The JSON path of the invalid value, rooted at `$`.
  final String path;

  @override
  String toString() => 'TapformStyleFormatException at $path: $message';
}
