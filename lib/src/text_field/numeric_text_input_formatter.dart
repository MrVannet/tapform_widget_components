import 'package:flutter/services.dart';

/// Keeps only characters valid in a plain number. Internal.
///
/// Digits are always kept. When [allowNegative] is true, one `-` is kept if
/// it is the first character. Every other character is removed, so pasting
/// `12a3` yields `123`. The caret stays after the last kept character that
/// preceded it.
///
/// When [allowDecimal] is true, both `.` and `,` are accepted as the decimal
/// separator, because many locales show `,` on the decimal keypad. The
/// result always uses `.`. At most one separator is kept:
///
/// * A decimal point already in the field stays where it is; another
///   separator typed or pasted elsewhere is ignored.
/// * Otherwise, if the text mixes `.` and `,` (as in a pasted `1,234.56` or
///   `1.234,56`), the last separator is the decimal one and the others are
///   treated as thousands separators.
/// * Otherwise the first separator is the decimal one.
class NumericTextInputFormatter extends TextInputFormatter {
  /// Creates a numeric formatter.
  const NumericTextInputFormatter({
    required this.allowDecimal,
    required this.allowNegative,
  });

  /// Whether one decimal separator (`.` or `,`, kept as `.`) is allowed.
  final bool allowDecimal;

  /// Whether a leading `-` sign is allowed.
  final bool allowNegative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, text.length)
        : text.length;
    final decimalIndex = allowDecimal ? _decimalIndex(oldValue, text) : -1;
    final buffer = StringBuffer();
    var caretOffset = 0;
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      String? kept;
      if (char.codeUnitAt(0) >= 0x30 && char.codeUnitAt(0) <= 0x39) {
        kept = char;
      } else if (char == '-' && allowNegative && buffer.isEmpty) {
        kept = char;
      } else if (i == decimalIndex) {
        kept = '.';
      }
      if (kept != null) {
        buffer.write(kept);
        if (i < caret) caretOffset++;
      }
    }
    final result = buffer.toString();
    if (result == text) return newValue;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: caretOffset),
    );
  }

  static bool _isSeparator(String char) => char == '.' || char == ',';

  /// The index in [text] of the separator to keep as the decimal point, or
  /// -1 when there is none.
  static int _decimalIndex(TextEditingValue oldValue, String text) {
    final kept = _survivingDecimalIndex(oldValue, text);
    if (kept != -1) return kept;

    final separators = [
      for (var i = 0; i < text.length; i++)
        if (_isSeparator(text[i])) i,
    ];
    if (separators.isEmpty) return -1;
    final mixed = separators.any((i) => text[i] != text[separators.first]);
    return mixed ? separators.last : separators.first;
  }

  /// The index in [text] of the decimal point that was already in
  /// [oldValue], if the edit left it in place; otherwise -1.
  ///
  /// [oldValue] is already formatted, so it holds at most one `.`. The edit
  /// replaced the old selection, so the point survives when it lies outside
  /// that range and the text on its side of the range is unchanged.
  static int _survivingDecimalIndex(TextEditingValue oldValue, String text) {
    final old = oldValue.text;
    final dot = old.indexOf('.');
    final selection = oldValue.selection;
    if (dot == -1 || !selection.isValid) return -1;
    final start = selection.start.clamp(0, old.length);
    final end = selection.end.clamp(0, old.length);

    int index;
    if (dot < start && text.startsWith(old.substring(0, start))) {
      index = dot;
    } else if (dot >= end && text.endsWith(old.substring(end))) {
      index = text.length - (old.length - dot);
    } else {
      return -1;
    }
    return index >= 0 && index < text.length && text[index] == '.' ? index : -1;
  }
}
