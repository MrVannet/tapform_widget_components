/// The visual style of a text field.
///
/// Every field in the package (`TapformTextField`, `TapformDateField`,
/// `TapformDropdownField` and the others) accepts a variant. The variant
/// picks the default surface, border and label treatment. Shape
/// (`TapformTextFieldShape`) and size (`TapformTextFieldSize`) are
/// independent of it, so any variant can be combined with any shape and
/// size, and every visual property can still be overridden with a
/// `TapformTextFieldStyle`.
///
/// [rounded], [pill], [floating] and [minimal] are configurations of the
/// same renderer as [outlined], [filled] and [borderless], not separate
/// engines.
enum TapformTextFieldVariant {
  /// A visible border around the field with a transparent background. The
  /// label sits in a notch in the border when it floats (Material 3
  /// outlined field).
  outlined,

  /// A solid, theme-derived background without a border until focused
  /// (Material 3 filled field).
  filled,

  /// A line under the field only.
  underline,

  /// No border or background. A focus ring appears while the field has
  /// focus, so keyboard users can always see where they are.
  borderless,

  /// A soft border and background with large rounded corners.
  rounded,

  /// A fully rounded (stadium) field with a filled background, suited to
  /// search bars.
  pill,

  /// An outlined field whose label always has room to float, with an
  /// emphasised floating label.
  floating,

  /// A gradient border, which can rotate slowly while the field has focus.
  gradient,

  /// A raised surface with a soft shadow that deepens on focus.
  shadow,

  /// A translucent, blurred "liquid glass" surface inspired by iOS. Inspired
  /// by, not a reproduction of, Apple's native rendering. Falls back to an
  /// opaque surface when the platform asks for high contrast.
  glass,

  /// A soft-UI surface that appears extruded from (or pressed into) the
  /// background. Works best on a background of the same colour as the
  /// field.
  neumorphic,

  /// A lightweight, compact field with a subtle background and its label
  /// above the input.
  minimal,
}

/// Input presets of `TapformTextField`.
///
/// A preset chooses the keyboard, input action, autofill hints, obscuring,
/// autocorrect, line count, default formatters and default icons. Each
/// choice can be overridden with the matching `TapformTextField` parameter.
///
/// Inputs that are not free text have their own widgets: `TapformDateField`,
/// `TapformTimeField`, `TapformDropdownField`, `TapformAutocompleteField`,
/// `TapformFileField`, `TapformOtpField`, `TapformPinField`,
/// `TapformTagsField` and `TapformQuantityField`.
enum TapformTextFieldType {
  /// Single-line free text.
  text,

  /// Email address: email keyboard and autofill, whitespace removed, no
  /// autocorrect or suggestions.
  email,

  /// Password: obscured, with a show/hide toggle, password autofill and no
  /// suggestions.
  password,

  /// Search: search action, search icon and a clear button.
  search,

  /// Phone number with an optional country selector and as-you-type
  /// formatting. See `TapformPhoneOptions`.
  phone,

  /// Integer or decimal number. See `TapformNumberOptions`.
  number,

  /// Monetary amount with a currency symbol and grouping. See
  /// `TapformCurrencyOptions`.
  currency,

  /// Web address: URL keyboard, no autocorrect, optional scheme
  /// normalisation.
  url,

  /// Percentage with a `%` suffix. See `TapformPercentageOptions`.
  percentage,

  /// Multi-line text that grows with its content.
  multiline,

  /// Payment card number with grouping and brand detection. See
  /// `TapformCardOptions`. The package does not process payments and is not
  /// PCI compliant on its own.
  creditCard,
}

/// The default visual height of a field.
///
/// These are minimum heights, not fixed ones: a field grows for multi-line
/// text, a floating label and large accessibility text. Fields smaller than
/// 48 logical pixels still accept taps across a 48-pixel-high area unless
/// `TapformTextFieldStyle.tapTargetSize` is
/// `MaterialTapTargetSize.shrinkWrap`. Icon buttons inside [extraSmall] and
/// [small] fields are smaller than 48 pixels; prefer [medium] or larger for
/// touch-first screens.
enum TapformTextFieldSize {
  /// 32 logical pixels.
  extraSmall,

  /// 40 logical pixels.
  small,

  /// 48 logical pixels. The default.
  medium,

  /// 56 logical pixels.
  large,

  /// 64 logical pixels.
  extraLarge,
}

/// The geometry of a field, independent of its variant.
///
/// For other corner radii set `TapformTextFieldStyle.borderRadius`; for an
/// arbitrary border pass `InputBorder`s to the field's `enabledBorder`,
/// `focusedBorder`, `errorBorder`, `focusedErrorBorder` and
/// `disabledBorder`.
enum TapformTextFieldShape {
  /// Sharp corners (0 logical pixels).
  square,

  /// 4-pixel corners.
  smallRounded,

  /// 8-pixel corners.
  mediumRounded,

  /// 16-pixel corners.
  largeRounded,

  /// 24-pixel corners.
  extraRounded,

  /// Fully rounded ends (a stadium).
  pill,

  /// Continuous ("squircle") corners, the smooth curvature used by iOS,
  /// sized by `TapformTextFieldStyle.borderRadius` (default 12). An
  /// outlined field with this shape floats its label inside the field
  /// instead of into a notch.
  squircle,
}

/// Interaction and validation states of a field.
///
/// Several states can apply at once, for example [focused] and [error].
/// When two states set the same property, the state declared later in this
/// enum wins, so the precedence is, from lowest to highest:
///
/// [idle] < [filled] < [hovered] < [focused] < [loading] < [readOnly] <
/// [success] < [warning] < [error] < [disabled].
///
/// Only one of [success], [warning] and [error] applies at a time; [error]
/// wins over [warning], which wins over [success].
enum TapformFieldState {
  /// The base state; always applies.
  idle,

  /// The field has a value.
  filled,

  /// A mouse pointer is over the field.
  hovered,

  /// The field has keyboard focus.
  focused,

  /// The field is loading (`isLoading`) or running an asynchronous
  /// validator.
  loading,

  /// The value can be selected and copied but not changed.
  readOnly,

  /// The value was accepted (`successText` is set).
  success,

  /// The value needs attention but is not an error (`warningText` is set).
  warning,

  /// The value failed validation or `errorText` is set.
  error,

  /// The field does not accept input or focus.
  disabled,
}

/// Where a field shows its label.
enum TapformLabelPlacement {
  /// Inside the field. The label rests in the input area and floats above
  /// the text as configured by `floatingLabelBehavior`.
  inside,

  /// Above the field, outside its border. The default for
  /// [TapformTextFieldVariant.minimal].
  above,
}
