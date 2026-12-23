import 'package:flutter/widgets.dart';

import 'formatters/url_normalizer.dart';
import 'tapform_input_options.dart';

/// Validates a text value asynchronously, for example against a server.
///
/// Resolves to an error message, or `null` when the value is valid. It may
/// throw; the field then shows its async-validation failure text instead of
/// a result. Results for a value that has since changed are discarded.
///
/// ```dart
/// TapformAsyncValidator usernameAvailable = (value) async {
///   final taken = await api.isUsernameTaken(value);
///   return taken ? 'That username is taken' : null;
/// };
/// ```
typedef TapformAsyncValidator = Future<String?> Function(String value);

/// Reusable validators for `TapformTextField.validator` and any other
/// [FormField].
///
/// Each method returns a [FormFieldValidator] that yields the given
/// `message` when the value is invalid and `null` when it is valid. Messages
/// are always supplied by the caller, so they can be localised.
///
/// Every validator except [required] and [requiredValue] accepts an empty
/// value, so combine them with [compose] (or [composeAll] for non-text
/// fields):
///
/// ```dart
/// validator: TapformValidators.compose([
///   TapformValidators.required('Email is required'),
///   TapformValidators.email('Enter a valid email address'),
/// ]),
/// ```
///
/// Validators never log or keep the values they check, so they are safe for
/// passwords, codes and card numbers.
abstract final class TapformValidators {
  /// Fails when the value is `null`, empty or only whitespace.
  static FormFieldValidator<String> required(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  /// Fails when a non-empty value is not shaped like `name@domain.tld`.
  ///
  /// This is a pragmatic check for typos, not full RFC 5322 validation.
  static FormFieldValidator<String> email(String message) => (value) =>
      value == null || value.isEmpty || _email.hasMatch(value) ? null : message;

  /// Fails when a non-empty value has fewer than [length] characters.
  ///
  /// Characters are user-perceived characters (grapheme clusters), so an
  /// emoji or a Khmer consonant with its vowel sign counts once.
  static FormFieldValidator<String> minLength(int length, String message) =>
      (value) =>
          value == null || value.isEmpty || value.characters.length >= length
              ? null
              : message;

  /// Fails when the value has more than [length] characters (grapheme
  /// clusters).
  static FormFieldValidator<String> maxLength(int length, String message) =>
      (value) =>
          value == null || value.characters.length <= length ? null : message;

  /// Fails when a non-empty value does not match [pattern]: the
  /// custom regular-expression validator.
  ///
  /// The pattern is matched against the whole value only if it is anchored
  /// with `^` and `$`.
  static FormFieldValidator<String> pattern(RegExp pattern, String message) =>
      (value) => value == null || value.isEmpty || pattern.hasMatch(value)
          ? null
          : message;

  /// Fails when a non-empty password is shorter than [minLength]
  /// characters (grapheme clusters) or lacks a required kind of character.
  ///
  /// Upper and lower case are Unicode letter categories; a symbol is any
  /// character that is not a letter, digit or whitespace.
  static FormFieldValidator<String> password(
    String message, {
    int minLength = 8,
    bool requireUppercase = false,
    bool requireLowercase = false,
    bool requireDigit = false,
    bool requireSymbol = false,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        if (value.characters.length < minLength) return message;
        if (requireUppercase && !_upper.hasMatch(value)) return message;
        if (requireLowercase && !_lower.hasMatch(value)) return message;
        if (requireDigit && !_digit.hasMatch(value)) return message;
        if (requireSymbol && !_symbol.hasMatch(value)) return message;
        return null;
      };

  /// Fails when a non-empty value is not a phone number with [minDigits] to
  /// [maxDigits] digits.
  ///
  /// Digits, spaces, `-`, `(`, `)`, `.` and one leading `+` are allowed;
  /// only digits are counted. For per-country lengths, use
  /// `TapformPhoneNumber.hasValidLength`.
  static FormFieldValidator<String> phone(
    String message, {
    int minDigits = 6,
    int maxDigits = 15,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        if (!_phone.hasMatch(value)) return message;
        final digits = value.replaceAll(RegExp(r'[^0-9]'), '').length;
        return digits >= minDigits && digits <= maxDigits ? null : message;
      };

  /// Fails when a non-empty value is not a whole number.
  ///
  /// Accepts the text of the package's number fields: an optional leading
  /// `-` (when [allowNegative]), digits, and `,` or space group separators,
  /// which are ignored.
  static FormFieldValidator<String> integer(
    String message, {
    bool allowNegative = true,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        final cleaned = _ungroup(value);
        final pattern = allowNegative ? _signedInteger : _unsignedInteger;
        return pattern.hasMatch(cleaned) ? null : message;
      };

  /// Fails when a non-empty value is not a decimal number.
  ///
  /// Accepts an optional leading `-` (when [allowNegative]), digits, one
  /// `.` decimal separator, and `,` or space group separators, which are
  /// ignored.
  static FormFieldValidator<String> decimal(
    String message, {
    bool allowNegative = true,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        final number = _parseDecimal(value);
        if (number == null) return message;
        return !allowNegative && number < 0 ? message : null;
      };

  /// Fails when a non-empty value is not a number, or is below [min] or
  /// above [max]. Parses like [decimal].
  static FormFieldValidator<String> numberRange(
    String message, {
    num? min,
    num? max,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        final number = _parseDecimal(value);
        if (number == null) return message;
        if (min != null && number < min) return message;
        if (max != null && number > max) return message;
        return null;
      };

  /// Fails when a non-empty value is not an amount in [options] (see
  /// `TapformCurrencyOptions.parse`), or is below [min] or above [max].
  ///
  /// Amounts are compared in integer minor units, so there is no
  /// floating-point rounding.
  static FormFieldValidator<String> currency(
    String message, {
    TapformCurrencyOptions options = TapformCurrencyOptions.usd,
    TapformMoney? min,
    TapformMoney? max,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        final money = options.parse(value);
        if (money == null) return message;
        if (min != null && _compareMoney(money, min) < 0) return message;
        if (max != null && _compareMoney(money, max) > 0) return message;
        return null;
      };

  /// Fails when a non-empty value is not a web address.
  ///
  /// The host must contain a dot or be `localhost`. When a scheme is given
  /// it must be one of [schemes]; when it is missing the value fails only
  /// if [requireScheme] is true.
  static FormFieldValidator<String> url(
    String message, {
    bool requireScheme = false,
    Set<String> schemes = const {'http', 'https'},
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        if (value.contains(RegExp(r'\s'))) return message;
        final hasScheme = hasUrlScheme(value);
        if (!hasScheme && requireScheme) return message;
        final uri = Uri.tryParse(hasScheme ? value : 'https://$value');
        if (uri == null) return message;
        if (!schemes.contains(uri.scheme.toLowerCase())) return message;
        final host = uri.host;
        if (host.isEmpty) return message;
        if (host != 'localhost' &&
            (!host.contains('.') ||
                host.startsWith('.') ||
                host.endsWith('.'))) {
          return message;
        }
        return null;
      };

  /// Fails when a non-empty value is not a percentage from [min] to [max].
  ///
  /// The value is in percent units (`12.5` is 12.5 %), with an optional
  /// trailing `%`.
  static FormFieldValidator<String> percentage(
    String message, {
    num min = 0,
    num max = 100,
  }) =>
      (value) {
        if (value == null || value.isEmpty) return null;
        var text = value.trim();
        if (text.endsWith('%')) text = text.substring(0, text.length - 1);
        final number = _parseDecimal(text);
        if (number == null || number < min || number > max) return message;
        return null;
      };

  /// Fails when a non-empty value is not exactly [length] ASCII digits.
  static FormFieldValidator<String> otp(int length, String message) =>
      _exactDigits(length, message);

  /// Fails when a non-empty value is not exactly [length] ASCII digits.
  ///
  /// The same rule as [otp], named separately for readability.
  static FormFieldValidator<String> pin(int length, String message) =>
      _exactDigits(length, message);

  /// Fails when a non-empty value is not a plausible card number: 12 to 19
  /// digits (spaces and dashes ignored) that pass the Luhn checksum.
  ///
  /// This checks for typos only. It does not verify the card and provides
  /// no payment processing or PCI compliance.
  static FormFieldValidator<String> creditCard(String message) => (value) {
        if (value == null || value.isEmpty) return null;
        final digits = value.replaceAll(RegExp(r'[\s-]'), '');
        if (!RegExp(r'^[0-9]{12,19}$').hasMatch(digits)) return message;
        return TapformCardBrand.isLuhnValid(digits) ? null : message;
      };

  /// Fails when a non-empty value differs from [other], for example to
  /// confirm a password.
  ///
  /// [other] is read at validation time:
  ///
  /// ```dart
  /// validator: TapformValidators.matches(
  ///   () => passwordController.text,
  ///   'Passwords do not match',
  /// ),
  /// ```
  static FormFieldValidator<String> matches(
    ValueGetter<String?> other,
    String message,
  ) =>
      (value) =>
          value == null || value.isEmpty || value == other() ? null : message;

  /// Runs [validators] in order and returns the first error, or `null` when
  /// all pass.
  static FormFieldValidator<String> compose(
    List<FormFieldValidator<String>> validators,
  ) =>
      composeAll<String>(validators);

  /// Fails when the value is `null`, an empty or whitespace-only [String],
  /// or an empty [Iterable] or [Map]. For dates, dropdowns, files and other
  /// non-text fields.
  static FormFieldValidator<T> requiredValue<T>(String message) => (value) {
        if (value == null) return message;
        final Object object = value;
        if (object is String && object.trim().isEmpty) return message;
        if (object is Iterable && object.isEmpty) return message;
        if (object is Map && object.isEmpty) return message;
        return null;
      };

  /// Runs [validators] in order and returns the first error, or `null` when
  /// all pass. The generic form of [compose].
  static FormFieldValidator<T> composeAll<T>(
    List<FormFieldValidator<T>> validators,
  ) =>
      (value) {
        for (final validator in validators) {
          final error = validator(value);
          if (error != null) return error;
        }
        return null;
      };

  static FormFieldValidator<String> _exactDigits(int length, String message) {
    final pattern = RegExp('^[0-9]{$length}\$');
    return (value) => value == null || value.isEmpty || pattern.hasMatch(value)
        ? null
        : message;
  }

  static String _ungroup(String value) =>
      value.replaceAll(RegExp(r'[,\s\u00A0\u202F]'), '');

  static num? _parseDecimal(String value) {
    final cleaned = _ungroup(value);
    if (!_decimal.hasMatch(cleaned)) return null;
    return num.tryParse(cleaned);
  }

  static int _compareMoney(TapformMoney a, TapformMoney b) {
    final digits =
        a.decimalDigits > b.decimalDigits ? a.decimalDigits : b.decimalDigits;
    BigInt scaled(TapformMoney m) =>
        BigInt.from(m.minorUnits) *
        BigInt.from(10).pow(digits - m.decimalDigits);
    return scaled(a).compareTo(scaled(b));
  }

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _upper = RegExp(r'\p{Lu}', unicode: true);
  static final RegExp _lower = RegExp(r'\p{Ll}', unicode: true);
  static final RegExp _digit = RegExp(r'\p{Nd}', unicode: true);
  static final RegExp _symbol = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);
  static final RegExp _phone = RegExp(r'^\+?[0-9\s\-().]+$');
  static final RegExp _signedInteger = RegExp(r'^-?[0-9]+$');
  static final RegExp _unsignedInteger = RegExp(r'^[0-9]+$');
  static final RegExp _decimal = RegExp(r'^-?([0-9]+\.?[0-9]*|\.[0-9]+)$');
}
