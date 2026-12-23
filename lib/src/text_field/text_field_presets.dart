import 'package:flutter/services.dart';

import 'numeric_text_input_formatter.dart';
import 'tapform_text_field.dart';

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
  });

  /// Returns the preset for [type]. [allowDecimal] and [allowNegative] apply
  /// to [TapformTextFieldType.numeric] only.
  factory TextFieldPreset.of(
    TapformTextFieldType type, {
    required bool allowDecimal,
    required bool allowNegative,
  }) {
    return switch (type) {
      TapformTextFieldType.standard => const TextFieldPreset._(
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
        ),
      TapformTextFieldType.email => TextFieldPreset._(
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
          formatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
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
      TapformTextFieldType.numeric => TextFieldPreset._(
          keyboardType: TextInputType.numberWithOptions(
            decimal: allowDecimal,
            signed: allowNegative,
          ),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          formatters: [
            NumericTextInputFormatter(
              allowDecimal: allowDecimal,
              allowNegative: allowNegative,
            ),
          ],
        ),
      TapformTextFieldType.multiline => const TextFieldPreset._(
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          minLines: 3,
          maxLines: null,
        ),
    };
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
}
