import 'package:flutter/services.dart';

import '../tapform_input_options.dart';
import 'pattern_input_formatter.dart';

/// Formats a phone number for [country]. Internal.
///
/// Without a country, a full international number is kept: one leading `+`
/// and up to 15 digits, ungrouped.
///
/// With a country:
/// * a pasted or autofilled number that starts with `+` and the country's
///   dial code loses the code, so `+855 12 345 678` becomes `12 345 678`;
/// * a leading trunk `0` is kept in front of the pattern and does not count
///   towards [TapformCountry.maxDigits], so `097 123 4567` fits a country
///   with nine significant digits;
/// * digits are grouped with [TapformCountry.pattern] when [formatAsYouType]
///   is true.
class PhoneInputFormatter extends TextInputFormatter {
  /// Creates a phone formatter.
  const PhoneInputFormatter({this.country, this.formatAsYouType = true});

  /// The selected country, or `null` for international input.
  final TapformCountry? country;

  /// Whether digits are grouped with the country's pattern.
  final bool formatAsYouType;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final country = this.country;
    if (country == null) {
      return formatDigitsInPattern(
        oldValue,
        newValue,
        patternFor: (_) => null,
        maxDigitsFor: (_) => 15,
        allowLeadingPlus: true,
      );
    }
    final pattern = formatAsYouType ? country.pattern : null;
    return formatDigitsInPattern(
      oldValue,
      _withoutDialCode(newValue, country),
      patternFor: (digits) => pattern == null
          ? null
          : digits.startsWith('0')
              ? '#$pattern'
              : pattern,
      maxDigitsFor: (digits) =>
          digits.startsWith('0') ? country.maxDigits + 1 : country.maxDigits,
    );
  }
}

/// Removes a leading `+` and [country]'s dial code from [value], keeping
/// the caret among the remaining characters.
TextEditingValue _withoutDialCode(
  TextEditingValue value,
  TapformCountry country,
) {
  final text = value.text;
  final start = text.length - text.trimLeft().length;
  if (start >= text.length || text[start] != '+') return value;
  final dial = digitsOf(country.dialCode);
  var matched = 0;
  var end = start + 1;
  while (end < text.length && matched < dial.length) {
    final digit = asciiDigitOf(text.codeUnitAt(end));
    if (digit != null) {
      if (digit != dial[matched]) return value;
      matched++;
    } else if (text[end] != ' ' &&
        text[end] != '-' &&
        text[end] != '(' &&
        text[end] != ')') {
      return value;
    }
    end++;
  }
  if (matched < dial.length) return value;
  int shift(int offset) => offset <= end ? 0 : offset - end;
  final selection = value.selection;
  return TextEditingValue(
    text: text.substring(end),
    selection: selection.isValid
        ? TextSelection(
            baseOffset: shift(selection.baseOffset),
            extentOffset: shift(selection.extentOffset),
          )
        : const TextSelection.collapsed(offset: -1),
  );
}

/// Reformats [text] for [country], as if it had been typed. Internal.
String formatPhoneText(
  String text, {
  required TapformCountry? country,
  bool formatAsYouType = true,
}) {
  return PhoneInputFormatter(
    country: country,
    formatAsYouType: formatAsYouType,
  )
      .formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      )
      .text;
}
