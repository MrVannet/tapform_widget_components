import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/numeric_text_input_formatter.dart';

String format(String text, {bool decimal = false, bool negative = false}) {
  return NumericTextInputFormatter(
    allowDecimal: decimal,
    allowNegative: negative,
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

/// Applies an edit to [old] (already formatted) with the caret or selection
/// at [start]..[end], replacing that range with [inserted].
TextEditingValue edit(
  String old,
  int start,
  int end,
  String inserted, {
  bool decimal = true,
}) {
  final text = old.replaceRange(start, end, inserted);
  return NumericTextInputFormatter(
    allowDecimal: decimal,
    allowNegative: true,
  ).formatEditUpdate(
    TextEditingValue(
      text: old,
      selection: TextSelection(baseOffset: start, extentOffset: end),
    ),
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: start + inserted.length),
    ),
  );
}

void main() {
  test('keeps digits only by default', () {
    expect(format('12a3'), '123');
    expect(format('-1.5'), '15');
  });

  test('allows one leading minus when negative is allowed', () {
    expect(format('-12', negative: true), '-12');
    expect(format('1-2', negative: true), '12');
    expect(format('--1', negative: true), '-1');
  });

  test('allows one decimal point when decimal is allowed', () {
    expect(format('1.2.3', decimal: true), '1.23');
    expect(format('-0.5x', decimal: true, negative: true), '-0.5');
  });

  group('comma as the decimal separator', () {
    test('a comma is kept as a point', () {
      expect(format('1,5', decimal: true), '1.5');
      expect(format('-0,25', decimal: true, negative: true), '-0.25');
    });

    test('a comma is removed when decimals are not allowed', () {
      expect(format('1,5'), '15');
    });

    test('with one kind of separator, the first one wins', () {
      expect(format('1,2,3', decimal: true), '1.23');
      expect(format('1,234', decimal: true), '1.234');
    });

    test('mixed separators: the last one is decimal, others are grouping', () {
      expect(format('1,234.56', decimal: true), '1234.56');
      expect(format('1.234,56', decimal: true), '1234.56');
      expect(format('1,234,567.8', decimal: true), '1234567.8');
      expect(format('1.234.567,8', decimal: true), '1234567.8');
    });

    test('typing a second separator keeps the existing decimal point', () {
      expect(edit('1.5', 3, 3, ',').text, '1.5');
      expect(edit('1.5', 3, 3, '.').text, '1.5');
      // Before the existing point: the point stays where it is.
      expect(edit('15.3', 1, 1, ',').text, '15.3');
      expect(edit('15.3', 1, 1, ',').selection.baseOffset, 1);
    });

    test('pasting over a selection that holds the point re-reads it', () {
      expect(edit('1.5', 0, 3, '1.234,56').text, '1234.56');
      expect(edit('1.5', 1, 3, ',75').text, '1.75');
    });

    test('pasting next to the point keeps it', () {
      expect(edit('1.5', 3, 3, '1,234').text, '1.51234');
      expect(edit('9.5', 0, 1, '1,234').text, '1234.5');
    });

    test('deleting the point leaves digits only', () {
      expect(edit('12.5', 2, 3, '').text, '125');
    });
  });

  test('keeps the caret after the kept characters', () {
    const formatter = NumericTextInputFormatter(
      allowDecimal: false,
      allowNegative: false,
    );
    final result = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '1a2b3',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );
    expect(result.text, '123');
    expect(result.selection.baseOffset, 2);
  });
}
