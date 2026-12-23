import 'package:flutter/services.dart';

import 'formatters/card_number_formatter.dart';
import 'formatters/number_input_formatter.dart';
import 'formatters/phone_input_formatter.dart';
import 'tapform_input_options.dart';
import 'tapform_text_field_types.dart';

/// Default configuration of each [TapformTextFieldType]. Internal.
class TextFieldPreset {
  const TextFieldPreset._({
    required this.keyboardType,
    required this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.minLines,
    this.maxLines = 1,
    this.formatters = const [],
    this.showClearButton = false,
    this.showSearchIcon = false,
    this.prefixText,
    this.suffixText,
  });

  /// Returns the preset for [type] with the type's options.
  factory TextFieldPreset.of(
    TapformTextFieldType type, {
    required TapformNumberOptions numberOptions,
    required TapformCurrencyOptions currencyOptions,
    required TapformPercentageOptions percentageOptions,
    required TapformCardOptions cardOptions,
    required TapformCountry? country,
    bool formatPhoneAsYouType = true,
  }) {
    final whitespace = FilteringTextInputFormatter.deny(RegExp(r'\s'));
    return switch (type) {
      TapformTextFieldType.text => const TextFieldPreset._(
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
        ),
      TapformTextFieldType.email => TextFieldPreset._(
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
          formatters: [whitespace],
        ),
      TapformTextFieldType.password => const TextFieldPreset._(
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.done,
          autofillHints: [AutofillHints.password],
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
        ),
      TapformTextFieldType.search => const TextFieldPreset._(
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.search,
          showClearButton: true,
          showSearchIcon: true,
        ),
      TapformTextFieldType.phone => TextFieldPreset._(
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: [
            if (country == null)
              AutofillHints.telephoneNumber
            else
              AutofillHints.telephoneNumberNational,
          ],
          autocorrect: false,
          enableSuggestions: false,
          formatters: [
            PhoneInputFormatter(
              country: country,
              formatAsYouType: formatPhoneAsYouType,
            ),
          ],
        ),
      TapformTextFieldType.number => TextFieldPreset._(
          keyboardType: TextInputType.numberWithOptions(
            decimal: numberOptions.allowDecimal,
            signed: numberOptions.allowNegative,
          ),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          formatters: [NumberInputFormatter(numberOptions)],
        ),
      TapformTextFieldType.currency => TextFieldPreset._(
          keyboardType: TextInputType.numberWithOptions(
            decimal: currencyOptions.decimalDigits > 0,
            signed: currencyOptions.allowNegative,
          ),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          formatters: [NumberInputFormatter(currencyOptions.numberOptions)],
          prefixText: currencyOptions.symbolPosition ==
                  TapformCurrencySymbolPosition.prefix
              ? _symbol(currencyOptions, before: true)
              : null,
          suffixText: currencyOptions.symbolPosition ==
                  TapformCurrencySymbolPosition.suffix
              ? _symbol(currencyOptions, before: false)
              : null,
        ),
      TapformTextFieldType.url => TextFieldPreset._(
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.url],
          autocorrect: false,
          enableSuggestions: false,
          formatters: [whitespace],
        ),
      TapformTextFieldType.percentage => TextFieldPreset._(
          keyboardType: TextInputType.numberWithOptions(
            decimal: percentageOptions.decimalDigits > 0,
            signed: percentageOptions.min < 0,
          ),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          formatters: [
            NumberInputFormatter(
              percentageOptions.numberOptions,
              min: percentageOptions.min,
              max: percentageOptions.max,
            ),
          ],
          suffixText: '%',
        ),
      TapformTextFieldType.multiline => const TextFieldPreset._(
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          minLines: 3,
          maxLines: null,
        ),
      TapformTextFieldType.creditCard => TextFieldPreset._(
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.creditCardNumber],
          autocorrect: false,
          enableSuggestions: false,
          formatters: [
            CardNumberFormatter(detectBrand: cardOptions.detectBrand),
          ],
        ),
    };
  }

  static String _symbol(TapformCurrencyOptions options,
      {required bool before}) {
    if (!options.symbolSpacing) return options.symbol;
    return before ? '${options.symbol} ' : ' ${options.symbol}';
  }

  /// Keyboard to show.
  final TextInputType keyboardType;

  /// Keyboard action button.
  final TextInputAction textInputAction;

  /// Autofill hints.
  final Iterable<String>? autofillHints;

  /// Whether the text is obscured (password).
  final bool obscureText;

  /// Whether autocorrect is enabled.
  final bool autocorrect;

  /// Whether keyboard suggestions are enabled.
  final bool enableSuggestions;

  /// Minimum visible lines.
  final int? minLines;

  /// Maximum visible lines; null grows without limit.
  final int? maxLines;

  /// Formatters applied before the caller's formatters.
  final List<TextInputFormatter> formatters;

  /// Whether the clear button is shown by default.
  final bool showClearButton;

  /// Whether a search prefix icon is shown by default.
  final bool showSearchIcon;

  /// Text before the input, such as a currency symbol.
  final String? prefixText;

  /// Text after the input, such as `%`.
  final String? suffixText;
}
