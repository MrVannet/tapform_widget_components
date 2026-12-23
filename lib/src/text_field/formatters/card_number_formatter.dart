import 'package:flutter/services.dart';

import '../tapform_input_options.dart';
import 'pattern_input_formatter.dart';

/// Groups a card number by its brand: `4242 4242 4242 4242` or
/// `3782 822463 10005`. Internal.
///
/// The brand is detected from the leading digits (see
/// [TapformCardBrand.detect]) and decides the grouping and the maximum
/// length. With [detectBrand] off, every number uses the default grouping.
/// Caret and backspace behaviour follow [PatternInputFormatter].
///
/// Never log or persist the values this formatter sees.
class CardNumberFormatter extends TextInputFormatter {
  /// Creates a card number formatter.
  const CardNumberFormatter({this.detectBrand = true});

  /// Whether the grouping follows the detected brand.
  final bool detectBrand;

  TapformCardBrand _brandOf(String digits) =>
      detectBrand ? TapformCardBrand.detect(digits) : TapformCardBrand.unknown;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) =>
      formatDigitsInPattern(
        oldValue,
        newValue,
        patternFor: (digits) =>
            _brandOf(digits).groups.map((n) => '#' * n).join(' '),
        maxDigitsFor: (digits) => _brandOf(digits).maxLength,
      );
}
