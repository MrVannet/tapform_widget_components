import 'package:flutter/widgets.dart';

/// Reusable validators for `TapformTextField.validator` and any other
/// [FormField].
///
/// Each method returns a [FormFieldValidator] that yields the given
/// `message` when the value is invalid and `null` when it is valid. Messages
/// are always supplied by the caller, so they can be localised.
///
/// Every validator except [required] accepts an empty value, so combine
/// them with [compose]:
///
/// ```dart
/// validator: TapformValidators.compose([
///   TapformValidators.required('Email is required'),
///   TapformValidators.email('Enter a valid email address'),
/// ]),
/// ```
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
  static FormFieldValidator<String> minLength(int length, String message) =>
      (value) =>
          value == null || value.isEmpty || value.characters.length >= length
              ? null
              : message;

  /// Fails when the value has more than [length] characters.
  static FormFieldValidator<String> maxLength(int length, String message) =>
      (value) =>
          value == null || value.characters.length <= length ? null : message;

  /// Fails when a non-empty value does not match [pattern].
  ///
  /// The pattern is matched against the whole value only if it is anchored
  /// with `^` and `$`.
  static FormFieldValidator<String> pattern(RegExp pattern, String message) =>
      (value) => value == null || value.isEmpty || pattern.hasMatch(value)
          ? null
          : message;

  /// Runs [validators] in order and returns the first error, or `null` when
  /// all pass.
  static FormFieldValidator<String> compose(
    List<FormFieldValidator<String>> validators,
  ) =>
      (value) {
        for (final validator in validators) {
          final error = validator(value);
          if (error != null) return error;
        }
        return null;
      };

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
}
