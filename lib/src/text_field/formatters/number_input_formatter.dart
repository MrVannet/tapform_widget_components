import 'package:flutter/services.dart';

import '../tapform_input_options.dart';
import 'formatter_utils.dart';

/// Keeps a number field's text in the shape described by
/// [TapformNumberOptions]. Internal.
///
/// * Digits are kept; Khmer, Arabic-Indic and full-width digits become
///   ASCII digits. Every other character is dropped.
/// * One leading `-` is kept when [TapformNumberOptions.allowNegative].
/// * With [TapformNumberOptions.allowDecimal], one decimal separator is
///   kept and written as [TapformNumberOptions.decimalSeparator]. Without
///   grouping both `.` and `,` are accepted as the separator (many decimal
///   keypads show `,`); with grouping only the configured separator is,
///   and group separators in the input are dropped.
/// * A typed character that would exceed
///   [TapformNumberOptions.decimalDigits], go above a positive [max] or go
///   below a negative [min] is refused. Pasted text with too many fraction
///   digits is truncated; pasted text outside those bounds is refused.
///   Values between zero and a positive [min] (or a negative [max]) are
///   allowed while typing, since they may be the start of a valid number;
///   a validator checks the full range.
/// * With grouping, the integer part is regrouped after every edit, and
///   backspacing over a group separator deletes the digit before it.
///
/// The caret keeps its place among the significant characters (digits,
/// sign and decimal separator).
class NumberInputFormatter extends TextInputFormatter {
  /// Creates a number formatter.
  const NumberInputFormatter(this.options, {this.min, this.max});

  /// The number shape to enforce.
  final TapformNumberOptions options;

  /// The smallest value that may be typed, when negative; `null` for no
  /// limit.
  final num? min;

  /// The largest value that may be typed, when positive; `null` for no
  /// limit.
  final num? max;

  bool get _allowDecimal => options.allowDecimal && options.decimalDigits != 0;

  bool _isGroupLiteral(String char) =>
      options.useGrouping && char == options.groupSeparator;

  bool _isSignificantOutput(String char) =>
      asciiDigitOf(char.codeUnitAt(0)) != null ||
      char == '-' ||
      (_allowDecimal && char == options.decimalSeparator);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final edited = options.useGrouping
        ? expandLiteralDeletion(oldValue, newValue, _isGroupLiteral)
        : newValue;
    final text = edited.text;
    final caret = caretOf(edited);
    final decimalIndex = _allowDecimal ? _decimalIndex(oldValue, text) : -1;

    var negative = false;
    var seenDecimal = false;
    final integer = StringBuffer();
    final fraction = StringBuffer();
    var significantBeforeCaret = 0;
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      final digit = asciiDigitOf(char.codeUnitAt(0));
      var kept = false;
      if (digit != null) {
        (seenDecimal ? fraction : integer).write(digit);
        kept = true;
      } else if (char == '-' &&
          options.allowNegative &&
          !negative &&
          integer.isEmpty &&
          !seenDecimal) {
        negative = true;
        kept = true;
      } else if (i == decimalIndex) {
        seenDecimal = true;
        kept = true;
      }
      if (kept && i < caret) significantBeforeCaret++;
    }

    var fractionText = fraction.toString();
    final limit = options.decimalDigits;
    if (limit != null && fractionText.length > limit) {
      if (_isTyped(oldValue, edited)) return oldValue;
      fractionText = fractionText.substring(0, limit);
      final total = (negative ? 1 : 0) + integer.length + 1 + limit;
      if (significantBeforeCaret > total) significantBeforeCaret = total;
    }

    final integerText = integer.toString();
    if (integerText.isNotEmpty || fractionText.isNotEmpty) {
      final magnitude = _valueOf(integerText, fractionText);
      final max = this.max;
      final min = this.min;
      // The largest magnitude allowed for this sign, or null for no limit.
      final limit = negative
          ? (min != null && min < 0 ? -min : null)
          : (max != null && max > 0 ? max : null);
      if (limit != null && magnitude > limit) {
        // Still allow edits that move towards the range, such as deleting.
        final previous = options.parse(oldValue.text);
        final previousMagnitude = previous?.abs();
        final sameSign = previous != null && (previous < 0) == negative;
        if (!sameSign || magnitude > previousMagnitude!) return oldValue;
      }
    }

    final grouped = options.useGrouping
        ? groupDigits(integerText, options.groupSeparator)
        : integerText;
    final result = '${negative ? '-' : ''}$grouped'
        '${seenDecimal ? '${options.decimalSeparator}$fractionText' : ''}';
    final resultCaret = offsetAfterSignificant(
      result,
      significantBeforeCaret,
      _isSignificantOutput,
    );
    return resultValue(newValue, result, resultCaret);
  }

  static num _valueOf(String integer, String fraction) =>
      double.parse('${integer.isEmpty ? '0' : integer}'
          '${fraction.isEmpty ? '' : '.$fraction'}');

  /// Whether the edit inserted at most one character (typing rather than
  /// pasting).
  static bool _isTyped(TextEditingValue oldValue, TextEditingValue newValue) {
    final selection = oldValue.selection;
    final replaced = selection.isValid ? selection.end - selection.start : 0;
    final inserted = newValue.text.length - (oldValue.text.length - replaced);
    return inserted <= 1;
  }

  bool _isDecimalCandidate(String char) {
    if (char == options.decimalSeparator) return true;
    if (options.useGrouping) return false;
    return char == '.' || char == ',';
  }

  /// The index in [text] of the separator to keep as the decimal point, or
  /// -1 when there is none.
  int _decimalIndex(TextEditingValue oldValue, String text) {
    final kept = _survivingDecimalIndex(oldValue, text);
    if (kept != -1) return kept;
    final candidates = [
      for (var i = 0; i < text.length; i++)
        if (_isDecimalCandidate(text[i])) i,
    ];
    if (candidates.isEmpty) return -1;
    if (!options.useGrouping) {
      final mixed = candidates.any((i) => text[i] != text[candidates.first]);
      if (mixed) return candidates.last;
    }
    return candidates.first;
  }

  /// The index in [text] of the decimal separator already in [oldValue],
  /// if the edit left it in place; otherwise -1.
  int _survivingDecimalIndex(TextEditingValue oldValue, String text) {
    final old = oldValue.text;
    final separator = options.decimalSeparator;
    final dot = old.indexOf(separator);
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
    return index >= 0 && index < text.length && text[index] == separator
        ? index
        : -1;
  }
}
