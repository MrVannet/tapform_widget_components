## 0.0.1

Initial release.

### TapformButton
* Variants: primary, tonal, outlined, text, gradient and glass; named
  constructors `.primary`, `.tonal`, `.outlined`, `.text`, `.pill`,
  `.gradient`, `.glass`, `.icon` and `.loading`.
* Five sizes (extra small 32, small 40, medium 48, large 56, extra large 64)
  with a 48×48 tap target on every platform; `tapTargetSize: shrinkWrap`
  opts out.
* Shapes: square, rounded, squircle, stadium, circle, or any
  `OutlinedBorder` through `customShape`.
* Gradient buttons (linear, radial or sweep) with ink ripples drawn on the
  gradient, an automatic readable foreground, a debug warning for low
  contrast and an optional animated gradient.
* Glass buttons inspired by iOS, built from Flutter's backdrop blur, tint,
  highlights and a gradient border; a solid fallback for high-contrast
  mode or by request. Not Apple's native Liquid Glass.
* Motion: press scale, duration, curve and haptic feedback through
  `TapformButtonMotion`; all animation stops when the platform asks for
  reduced motion.
* Leading and trailing icons, next to the label or pinned to the edges of a
  full-width button (`TapformButtonStyle.iconPosition`); custom child,
  `isFullWidth`, long press, tooltip, focus ring, mouse cursor.
* Synchronous or asynchronous `onPressed`: loading indicator with stable
  size, optional `loadingText` and custom `loadingWidget`, duplicate-press
  prevention, controlled `isLoading`, errors passed to `onError` or reported
  with `FlutterError.reportError`, safe when removed mid-action.
* Keeps keyboard focus while loading; loading state announced to screen
  readers; icon-only buttons require a semantic label.

### TapformQuantityStepper
* Decrease and increase buttons around a value, with `min`, `max`, `step`,
  hold-to-repeat, a custom formatter and screen-reader announcements.

### TapformTextField
* Eleven input types with named constructors: text, email, password,
  search, phone, number, currency, url, percentage, multiline and credit
  card.
  * Phone: country selector, formatting as you type, E.164 output.
  * Number, currency and percentage: configurable separators, grouping,
    decimals and range; currency amounts in exact integer minor units.
  * Credit card: brand detection, grouping, Luhn validation and masking
    when unfocused.
  * Password: strength meter.
  * URL: normalisation.
  * Non-ASCII digits are accepted and stored as ASCII.
* Twelve variants with named constructors: outlined, filled, underline,
  borderless, rounded, pill, floating, gradient, shadow, glass, neumorphic
  and minimal.
* Five sizes with exact heights (32–64 dp) and 48 dp tap targets; seven
  shapes, any `BorderRadius` or custom `InputBorder`s.
* Ten interaction states with fixed precedence and per-state styles; error,
  warning, success and helper messages with icons; counter; loading
  indicator; label inside or above.
* `Form` integration: `isRequired`, `validator`, debounced `asyncValidator`
  with stale-result protection, `validateOnChange`, `validateOnFocusLost`,
  `TapformTextField.validateForm`, `TapformTextFieldState.validateAsync`,
  `onValidationChanged`.
* Clear button, password toggle, debounced change callback, focus callback
  and state restoration.
* Motion: focus glow, error shake, animated gradient border, success check
  and counter pulse; reduced-motion support and optional haptics.
* Caller-owned controllers and focus nodes are never disposed; nothing
  typed is logged or persisted.
* `TapformValidators`: `required`, `email`, `minLength`, `maxLength`,
  `pattern`, `password`, `phone`, `integer`, `decimal`, `numberRange`,
  `currency`, `url`, `percentage`, `otp`, `pin`, `creditCard`, `matches`,
  `compose`, `requiredValue` and `composeAll`.

### Specialised fields
* `TapformDateField` and `TapformTimeField` with the Material pickers.
* `TapformDropdownField` (single and `.multiple`, searchable).
* `TapformAutocompleteField` (local or asynchronous suggestions).
* `TapformTagsField`.
* `TapformFileField` with an injectable picker.
* `TapformOtpField` and `TapformPinField`.
* `TapformQuantityField`.
* All of them share the text field's variants, sizes, states, theme and
  motion.

### Styling
* Immutable `TapformButtonStyle`, `TapformGlassStyle`, `TapformButtonMotion`,
  `TapformTextFieldStyle`, `TapformTextFieldStateStyle` and
  `TapformTextFieldMotion` with `copyWith`, `merge`, `lerp` and equality.
* `TapformComponentsTheme` `ThemeExtension`, holding `TapformButtonThemeData`
  (base, per-size, per-variant and named custom button styles, motion),
  `TapformTextFieldThemeData` (default variant and size, base, per-size and
  per-variant styles, motion) and animation settings.
* Light and dark mode from the Material `ColorScheme`; animated runtime
  theme changes; reduced-motion support.
* Strict JSON configuration (schema version 1) with path-based
  `TapformStyleFormatException` errors; JSON never executes code. Gradients,
  shadows and custom shapes are set in Dart only.
