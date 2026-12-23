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
* Standard, email, password, search, numeric and multiline presets.
* `Form` integration (validate, save, reset), `errorText` override,
  `errorMaxLines` and `helperMaxLines`.
* Clear button, password visibility toggle, debounced change callback.
* Preset input formatters followed by caller formatters; numeric preset with
  optional minus sign and decimal separator (`.` or `,`, stored as `.`).
* Caller-owned controllers and focus nodes are never disposed.
* `TapformValidators`: `required`, `email`, `minLength`, `maxLength`, `pattern`,
  `compose`.

### Styling
* Immutable `TapformButtonStyle`, `TapformGlassStyle`, `TapformButtonMotion`
  and `TapformTextFieldStyle` with `copyWith`, `merge`, `lerp` and equality.
* `TapformComponentsTheme` `ThemeExtension`, holding `TapformButtonThemeData`
  (base, per-size, per-variant and named custom button styles, motion), the
  text field style and animation settings.
* Light and dark mode from the Material `ColorScheme`; animated runtime
  theme changes; reduced-motion support.
* Strict JSON configuration (schema version 1) with path-based
  `TapformStyleFormatException` errors; JSON never executes code. Gradients,
  shadows and custom shapes are set in Dart only.
