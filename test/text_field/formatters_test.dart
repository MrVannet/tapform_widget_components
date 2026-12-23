import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/formatters/card_number_formatter.dart';
import 'package:tapform_widget_components/src/text_field/formatters/number_input_formatter.dart';
import 'package:tapform_widget_components/src/text_field/formatters/pattern_input_formatter.dart';
import 'package:tapform_widget_components/src/text_field/formatters/url_normalizer.dart';
import 'package:tapform_widget_components/src/text_field/tapform_input_options.dart';

TextEditingValue at(String text, [int? caret]) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret ?? text.length),
    );

/// Types [input] one character at a time at the caret, starting from
/// [start], and returns the final value.
TextEditingValue type(TextInputFormatter f, String input,
    {TextEditingValue start = TextEditingValue.empty}) {
  var value = start;
  for (final char in input.split('')) {
    value = replace(f, value, char);
  }
  return value;
}

/// Replaces the selection of [old] with [inserted], like a keyboard edit.
TextEditingValue replace(
    TextInputFormatter f, TextEditingValue old, String inserted) {
  final sel = old.selection.isValid
      ? old.selection
      : TextSelection.collapsed(offset: old.text.length);
  final text = old.text.replaceRange(sel.start, sel.end, inserted);
  return f.formatEditUpdate(old, at(text, sel.start + inserted.length));
}

/// Applies a backspace at the caret of [old].
TextEditingValue backspace(TextInputFormatter f, TextEditingValue old) {
  final caret = old.selection.baseOffset;
  final text = old.text.replaceRange(caret - 1, caret, '');
  return f.formatEditUpdate(old, at(text, caret - 1));
}

/// Applies a forward delete at the caret of [old].
TextEditingValue forwardDelete(TextInputFormatter f, TextEditingValue old) {
  final caret = old.selection.baseOffset;
  final text = old.text.replaceRange(caret, caret + 1, '');
  return f.formatEditUpdate(old, at(text, caret));
}

void main() {
  group('NumberInputFormatter', () {
    const grouped = NumberInputFormatter(TapformNumberOptions(
      allowDecimal: true,
      decimalDigits: 2,
      useGrouping: true,
    ));

    test('groups while typing and keeps the caret at the end', () {
      final value = type(grouped, '1234567.89');
      expect(value.text, '1,234,567.89');
      expect(value.selection.baseOffset, value.text.length);
    });

    test('drops letters and Khmer digits become ASCII', () {
      expect(type(grouped, '1a2b3').text, '123');
      expect(type(grouped, '១២៣៤').text, '1,234');
    });

    test('refuses a typed digit past decimalDigits', () {
      final value = type(grouped, '1.234');
      expect(value.text, '1.23');
    });

    test('truncates a paste with too many fraction digits', () {
      final value =
          grouped.formatEditUpdate(TextEditingValue.empty, at('1234.5678'));
      expect(value.text, '1,234.56');
      expect(value.selection.baseOffset, value.text.length);
    });

    test('a paste mixing separators keeps the configured decimal', () {
      final value =
          grouped.formatEditUpdate(TextEditingValue.empty, at('1,234.5'));
      expect(value.text, '1,234.5');
    });

    test('mid-text insertion keeps the caret after the inserted digit', () {
      // 1,234 -> insert 9 after "1," (offset 2) -> 19234 -> 19,234
      final value = replace(grouped, at('1,234', 2), '9');
      expect(value.text, '19,234');
      expect(value.selection.baseOffset, 2);
    });

    test('backspace over a group separator deletes the digit before it', () {
      final value = backspace(grouped, at('1,234', 2));
      expect(value.text, '234');
      expect(value.selection.baseOffset, 0);
    });

    test('forward delete over a group separator deletes the next digit', () {
      final value = forwardDelete(grouped, at('1,234', 1));
      expect(value.text, '134');
      expect(value.selection.baseOffset, 1);
    });

    test('backspace regroups and keeps the caret', () {
      final value = backspace(grouped, at('12,345', 6));
      expect(value.text, '1,234');
      expect(value.selection.baseOffset, 5);
    });

    test('a second decimal separator is ignored', () {
      expect(type(grouped, '1.2.3').text, '1.23');
    });

    test('negative only when allowed and only leading', () {
      expect(type(grouped, '-12').text, '12');
      const signed = NumberInputFormatter(
          TapformNumberOptions(allowNegative: true, useGrouping: true));
      expect(type(signed, '-1234').text, '-1,234');
      expect(type(signed, '12-3').text, '123');
    });

    test('without grouping both . and , are decimal separators', () {
      const plain = NumberInputFormatter(TapformNumberOptions(
        allowDecimal: true,
      ));
      expect(type(plain, '3,5').text, '3.5');
      expect(
          plain.formatEditUpdate(TextEditingValue.empty, at('1.234,56')).text,
          '1234.56');
    });

    test('custom separators', () {
      const eur = NumberInputFormatter(TapformNumberOptions(
        allowDecimal: true,
        decimalDigits: 2,
        useGrouping: true,
        groupSeparator: '.',
        decimalSeparator: ',',
      ));
      expect(type(eur, '1234,56').text, '1.234,56');
      final value = backspace(eur, at('1.234', 2));
      expect(value.text, '234');
    });

    test('max refuses typing past the limit', () {
      const limited = NumberInputFormatter(
        TapformNumberOptions(allowDecimal: true, decimalDigits: 1),
        max: 100,
      );
      expect(type(limited, '1000').text, '100');
      expect(type(limited, '100.5').text, '100.');
      expect(limited.formatEditUpdate(at('10'), at('500', 3)).text, '10');
      // Deleting is always possible.
      expect(backspace(limited, at('100', 3)).text, '10');
    });

    test('decimalDigits 0 disallows the separator', () {
      const whole = NumberInputFormatter(
          TapformNumberOptions(allowDecimal: true, decimalDigits: 0));
      expect(type(whole, '1.5').text, '15');
    });

    test('an unchanged value keeps the IME composing region', () {
      const composing = TextEditingValue(
        text: '12',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      );
      expect(grouped.formatEditUpdate(TextEditingValue.empty, composing),
          same(composing));
    });

    test('a changed value resets the composing region', () {
      const composing = TextEditingValue(
        text: '1234',
        selection: TextSelection.collapsed(offset: 4),
        composing: TextRange(start: 0, end: 4),
      );
      final value = grouped.formatEditUpdate(TextEditingValue.empty, composing);
      expect(value.text, '1,234');
      expect(value.composing, TextRange.empty);
    });

    test('an invalid selection places the caret at the end', () {
      const invalid = TextEditingValue(
        text: '1234',
        selection: TextSelection.collapsed(offset: -1),
      );
      final value = grouped.formatEditUpdate(TextEditingValue.empty, invalid);
      expect(value.text, '1,234');
      expect(value.selection.baseOffset, 5);
    });
  });

  group('PatternInputFormatter', () {
    const us = PatternInputFormatter(pattern: '(###) ###-####', maxDigits: 10);

    test('lays out digits while typing; literals only before digits', () {
      expect(type(us, '201').text, '(201');
      expect(type(us, '2015').text, '(201) 5');
      final value = type(us, '2015550123');
      expect(value.text, '(201) 555-0123');
      expect(value.selection.baseOffset, value.text.length);
    });

    test('limits to maxDigits', () {
      expect(type(us, '201555012399').text, '(201) 555-0123');
    });

    test('digits beyond the pattern are appended', () {
      const short = PatternInputFormatter(pattern: '## ##', maxDigits: 8);
      expect(type(short, '12345678').text, '12 345678');
    });

    test('paste of formatted text', () {
      expect(
          us.formatEditUpdate(TextEditingValue.empty, at('201-555-0123')).text,
          '(201) 555-0123');
    });

    test('backspace after a literal deletes the digit before it', () {
      final value = backspace(us, at('(201) 555', 5));
      expect(value.text, '(205) 55');
      expect(value.selection.baseOffset, 3);
    });

    test('backspace at the end removes trailing literals', () {
      final value = backspace(us, at('(201) 5', 7));
      expect(value.text, '(201');
      expect(value.selection.baseOffset, 4);
    });

    test('mid-text insertion keeps the caret', () {
      final value = replace(us, at('(201) 555', 2), '9');
      expect(value.text, '(290) 155-5');
      expect(value.selection.baseOffset, 3);
    });

    test('a leading plus is kept when allowed', () {
      const intl = PatternInputFormatter(allowLeadingPlus: true);
      expect(type(intl, '+855 12').text, '+85512');
      expect(type(intl, '8+55').text, '855');
      expect(type(const PatternInputFormatter(), '+1').text, '1');
    });

    test('without a pattern digits are kept as typed', () {
      expect(type(const PatternInputFormatter(), '12 34-56').text, '123456');
    });
  });

  group('CardNumberFormatter', () {
    const card = CardNumberFormatter();

    test('groups visa in fours', () {
      final value = type(card, '4242424242424242');
      expect(value.text, '4242 4242 4242 4242');
      expect(value.selection.baseOffset, value.text.length);
    });

    test('groups amex 4-6-5 and stops at 15 digits', () {
      expect(type(card, '3782822463100059').text, '3782 822463 10005');
    });

    test('backspace over a space deletes the digit before it', () {
      final value = backspace(card, at('4242 4', 5));
      expect(value.text, '4244');
      expect(value.selection.baseOffset, 3);
    });

    test('without brand detection uses the default grouping', () {
      expect(
          type(const CardNumberFormatter(detectBrand: false), '378282246310005')
              .text,
          '3782 8224 6310 005');
    });
  });

  group('normalizeUrl', () {
    test('adds https when the scheme is missing', () {
      expect(normalizeUrl(' example.com '), 'https://example.com');
      expect(normalizeUrl('localhost:3000'), 'https://localhost:3000');
      expect(normalizeUrl('example.com:8080/a'), 'https://example.com:8080/a');
    });

    test('keeps existing schemes and empty text', () {
      expect(normalizeUrl('http://example.com'), 'http://example.com');
      expect(normalizeUrl('mailto:a@b.co'), 'mailto:a@b.co');
      expect(normalizeUrl('  '), '');
    });
  });
}
