import 'package:flutter/services.dart';

import '../tapform_input_options.dart';
import 'formatter_utils.dart';

/// Lays digits out in a pattern such as `(###) ###-####`. Internal.
///
/// Only digits are kept (Khmer, Arabic-Indic and full-width digits become
/// ASCII digits), plus one leading `+` when [allowLeadingPlus] is true.
/// Each `#` in [pattern] takes the next digit; other pattern characters are
/// literals, inserted only once a digit follows them. Digits beyond the
/// pattern are appended without formatting, up to [maxDigits] digits in
/// total. Without a pattern the digits are kept as typed.
///
/// The caret keeps its place among the digits. Backspacing (or deleting)
/// over a literal also deletes the digit next to it, so the user never
/// gets stuck behind a separator the formatter would re-insert.
class PatternInputFormatter extends TextInputFormatter {
  /// Creates a pattern formatter.
  const PatternInputFormatter({
    this.pattern,
    this.maxDigits = 15,
    this.allowLeadingPlus = false,
  });

  /// The layout, with `#` for each digit, or `null` for none.
  final String? pattern;

  /// The most digits kept.
  final int maxDigits;

  /// Whether one leading `+` is kept.
  final bool allowLeadingPlus;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) =>
      formatDigitsInPattern(
        oldValue,
        newValue,
        patternFor: (_) => pattern,
        maxDigitsFor: (_) => maxDigits,
        allowLeadingPlus: allowLeadingPlus,
      );
}

bool _isLiteral(String char) =>
    asciiDigitOf(char.codeUnitAt(0)) == null && char != '+';

bool _isSignificant(String char) => !_isLiteral(char);

/// Formats [newValue] by laying its digits out in a pattern. The pattern
/// and digit limit may depend on the digits, as for card numbers.
/// Internal.
TextEditingValue formatDigitsInPattern(
  TextEditingValue oldValue,
  TextEditingValue newValue, {
  required String? Function(String digits) patternFor,
  required int Function(String digits) maxDigitsFor,
  bool allowLeadingPlus = false,
}) {
  final edited = expandLiteralDeletion(oldValue, newValue, _isLiteral);
  final text = edited.text;
  final caret = caretOf(edited);

  var plus = false;
  final digits = StringBuffer();
  var significantBeforeCaret = 0;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    final digit = asciiDigitOf(char.codeUnitAt(0));
    var kept = false;
    if (digit != null) {
      digits.write(digit);
      kept = true;
    } else if (char == '+' &&
        allowLeadingPlus &&
        !plus &&
        digits.isEmpty &&
        text.substring(0, i).trim().isEmpty) {
      plus = true;
      kept = true;
    }
    if (kept && i < caret) significantBeforeCaret++;
  }

  var digitText = digits.toString();
  final maxDigits = maxDigitsFor(digitText);
  if (digitText.length > maxDigits) {
    digitText = digitText.substring(0, maxDigits);
    final total = (plus ? 1 : 0) + maxDigits;
    if (significantBeforeCaret > total) significantBeforeCaret = total;
  }

  final pattern = patternFor(digitText);
  final buffer = StringBuffer(plus ? '+' : '');
  var index = 0;
  if (pattern != null) {
    for (var p = 0; p < pattern.length && index < digitText.length; p++) {
      final char = pattern[p];
      if (char == '#') {
        buffer.write(digitText[index++]);
      } else {
        buffer.write(char);
      }
    }
  }
  if (index < digitText.length) buffer.write(digitText.substring(index));

  final result = buffer.toString();
  final resultCaret =
      offsetAfterSignificant(result, significantBeforeCaret, _isSignificant);
  return resultValue(newValue, result, resultCaret);
}
