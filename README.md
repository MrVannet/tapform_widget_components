# tapform_widget_components

Lightweight, themeable **Button** and **TextField** components for Flutter.
They come with nine button types, a quantity stepper, safe async actions,
a text field with eleven input types and twelve visual variants, nine
specialised fields, sync and async validation, light/dark mode, a motion
system, central theming and optional JSON styling, and they have no
third-party dependencies.

The components wrap Flutter's Material widgets (`FilledButton`,
`OutlinedButton`, `TextButton`, `IconButton`, `TextField`, `FormField`,
`InputDecorator`, the Material date and time pickers). You keep
native focus, keyboard, semantics, ink, text editing and `Form` behaviour,
and colours you don't set follow your app's `ColorScheme` and Material
button themes.

## Features

- **`TapformButton`** with nine types: primary, tonal, outlined, pill,
  gradient, icon-only, loading and glass, plus a text button.
  - Five sizes (32–64 dp) and five shapes (square, rounded, squircle, pill,
    circle) or any custom `OutlinedBorder`, independent of the appearance.
  - Leading and trailing icons, full width, fixed or maximum sizes.
  - Sync or async `onPressed`: an async action shows a loading indicator
    (or your own widget and text), blocks duplicate presses and sends
    errors to `onError`. The button never changes size while loading.
  - A subtle press animation, optional haptic feedback, animated colour and
    border transitions.
- **`TapformQuantityStepper`**: a controlled quantity control with limits,
  step, long-press repeat and a custom formatter.
- **`TapformTextField`** with eleven input types (text, email, password,
  search, phone, number, currency, url, percentage, multiline, credit card)
  and twelve variants (outlined, filled, underline, borderless, rounded,
  pill, floating, gradient, shadow, glass, neumorphic, minimal).
  - Five sizes (32–64 dp), seven shapes or any `BorderRadius` or
    `InputBorder`, ten interaction states with fixed precedence and
    per-state styles.
  - `Form` integration with synchronous and debounced asynchronous
    validation, stale-result protection, `validateForm`, success and
    warning messages, a counter, a clear button, a password toggle and
    strength meter, and state restoration.
- **Specialised fields**: date, time, dropdown (single and multiple),
  autocomplete, tags, file, OTP, PIN and quantity, all styled like
  `TapformTextField`.
- **`TapformComponentsTheme`**: one `ThemeExtension` for everything, with
  layered button styles (base, per size, per appearance, named custom
  variants such as `danger`), motion settings, light and dark mode and
  animated theme changes.
- **JSON styling** with strict validation and clear error paths. JSON can
  never run code.
- **Accessibility**: 48×48 tap targets on every platform, a visible focus
  ring, screen-reader labels, loading announcements, keyboard activation,
  right-to-left layouts, large text and reduced motion.

## Installation

The package is distributed through GitHub and is not published on pub.dev.
Add it to your app's `pubspec.yaml` as a Git dependency:

```yaml
dependencies:
  tapform_widget_components:
    git:
      url: https://github.com/MrVannet/tapform_widget_components.git
      ref: v0.0.1 # a release tag; see the GitHub Releases page
```

Then run `flutter pub get`. For a private repository, your machine and CI
need Git access to it (for example an SSH key or a token).

```dart
import 'package:tapform_widget_components/tapform_widget_components.dart';
```

Requires Flutter 3.27 or later (Dart 3.6 or later). It's pure Dart, with no
platform channels.

## Buttons

### The nine button types

```dart
// 1. Solid primary. Its shape follows the theme; a radius of 0 gives
//    square corners.
TapformButton.primary(
  label: 'Save',
  leadingIcon: const Icon(Icons.save),
  onPressed: () async => repository.save(), // async: loading + no double submit
  onError: (error, stackTrace) => showError(error),
)

// 2. Outlined.
TapformButton.outlined(
  label: 'Details',
  style: const TapformButtonStyle(borderColor: Colors.teal, borderWidth: 2),
  onPressed: openDetails,
)

// 3. Tonal: a soft fill derived from the ColorScheme.
TapformButton.tonal(label: 'Add to list', onPressed: add)

// 4. Pill: any appearance with a stadium shape.
TapformButton.pill(
  label: 'Follow',
  variant: TapformButtonVariant.outlined,
  onPressed: follow,
)

// 5. Gradient: any LinearGradient, RadialGradient or SweepGradient.
TapformButton.gradient(
  label: 'Upgrade',
  gradient: const LinearGradient(colors: [Color(0xFFB3261E), Color(0xFFE65100)]),
  animateGradient: true, // slow rotation; off with reduced motion
  onPressed: upgrade,
)

// 6. Icon only, in any appearance. The semantic label is required.
TapformButton.icon(
  icon: const Icon(Icons.delete),
  semanticLabel: 'Delete item',
  tooltip: 'Delete',
  variant: TapformButtonVariant.tonal,
  shape: TapformButtonShape.rounded,
  onPressed: deleteItem,
)

// 7. Quantity stepper.
TapformQuantityStepper(
  value: quantity,
  min: 1,
  max: 10,
  onChanged: (value) => setState(() => quantity = value),
)

// 8. Loading state controlled by you (every type also accepts isLoading).
TapformButton.loading(
  isLoading: paying,
  label: 'Pay now',
  loadingText: 'Processing',
  onPressed: pay,
)

// 9. Liquid glass.
TapformButton.glass(
  label: 'Play',
  glass: const TapformGlassStyle(blurSigma: 16, opacity: 0.25),
  onPressed: play,
)
```

`TapformButton.text(...)` is a low-emphasis button without a border. The
default constructor takes any `variant`, so
`TapformButton(variant: TapformButtonVariant.tonal, ...)` is the same as
`TapformButton.tonal(...)`. `onPressed: null` disables a button.

### Async actions

When `onPressed` returns a `Future`, the button shows a loading state until
it completes and ignores presses in the meantime. Errors go to `onError`,
or to `FlutterError.reportError` when `onError` is `null`; they are never
swallowed. The loading state always ends, and removing the button
mid-action is safe.

Every returned future counts. `onPressed: () => Navigator.push(...)` keeps
the button loading until the pushed route is popped. Use a block body to
avoid that: `onPressed: () { Navigator.push(...); }`.

`isLoading` controls the loading state from outside. `loadingWidget`
replaces the indicator, `loadingText` adds text such as "Saving…", and the
button is sized for both states, so it never jumps.

### Sizes and shapes

| `TapformButtonSize` | Visual height |
|---|---:|
| `extraSmall` | 32 dp |
| `small` | 40 dp |
| `medium` (default) | 48 dp |
| `large` | 56 dp |
| `extraLarge` | 64 dp |

Heights are minimums, so large text grows a button instead of clipping it.
Whatever the visual size, the interactive area is at least 48×48 on every
platform; set `tapTargetSize: MaterialTapTargetSize.shrinkWrap` in the
style to opt out.

`TapformButtonShape` is `square`, `rounded`, `squircle` (smooth iOS-style
corners), `stadium` or `circle`, and `TapformButtonStyle.customShape` takes
any `OutlinedBorder`. Setting only `borderRadius` gives rounded corners.
With nothing set, buttons use your Material theme's shape (a pill in
Material 3) and icon buttons are circles.

### Customisation

Pass a `TapformButtonStyle` to `style` (per button) or to the theme. Every
property is optional:

| Group | Properties |
|---|---|
| Colours | `backgroundColor`, `foregroundColor`, `disabledBackgroundColor`, `disabledForegroundColor`, `backgroundOpacity`, `overlayColor`, `borderColor`, `shadowColor` |
| Geometry | `shape`, `customShape`, `borderRadius`, `borderWidth` |
| Layout | `width`, `height`, `minWidth`, `minHeight`, `maxWidth`, `maxHeight`, `padding`, `alignment`, `tapTargetSize` |
| Content | `iconSize`, `iconSpacing`, `iconPosition`, `textStyle`, `textAlign` |
| Effects | `elevation`, `shadows` (drawn around the shape only), `gradient`, `glass` |
| Loading | `loadingIndicatorSize`, `loadingIndicatorColor` |

The widget itself takes the content and interaction settings: `label` or
`child`, `leadingIcon`, `trailingIcon`, `icon`, `tooltip`, `semanticLabel`,
`size`, `shape`, `isFullWidth`, `onPressed`, `onLongPress`, `isLoading`,
`loadingWidget`, `loadingText`, `focusNode`, `autofocus`, `enableFeedback`,
`mouseCursor` and `motion`.

### Icons at the edges

By default the leading and trailing icons sit next to the label, and the
three are centred together. With `iconPosition: TapformIconPosition.edges`
the icons are pinned to the sides and the label stays centred between them,
even with a single icon:

```
besideLabel   [        ←  Next step  →        ]
edges         [ ←           Next step           → ]
```

```dart
TapformButton.primary(
  label: 'Next step',
  leadingIcon: const Icon(Icons.arrow_back),
  trailingIcon: const Icon(Icons.arrow_forward),
  isFullWidth: true,
  style: const TapformButtonStyle(iconPosition: TapformIconPosition.edges),
  onPressed: next,
)
```

- The icons move to the edges only when the button is wider than its
  content: with `isFullWidth` or a fixed `width`. A button that sizes to its
  label looks the same in both positions. Inside a `Row`, use `Expanded`
  together with `isFullWidth`.
- `textAlign` places the label between the icons (`start` gives a
  settings-row look).
- In right-to-left text the leading icon is on the right.
- Set it once for all buttons in the theme, per size or variant, or in JSON
  (`"iconPosition": "edges"`).

### Gradient buttons

Unless you set `foregroundColor`, the label is white or near-black,
whichever contrasts better with every colour of the gradient. In debug
builds a warning is printed when the label falls below 4.5:1 against any
gradient colour. Press, hover and focus highlights stay visible over the
gradient. A disabled gradient button shows the disabled colour.

### Glass buttons

The glass look blurs what's behind the button with a `BackdropFilter`
clipped to its shape, then adds a tint, a soft highlight and a specular
border. It is inspired by iOS materials, drawn with Flutter's own
rendering; it does not reproduce Apple's native Liquid Glass exactly.

`TapformGlassStyle` sets `blurSigma`, `opacity`, `tint`, `highlightColor`,
`borderGradient`, `innerShadowColor`, `fallbackColor` and `useFallback`.
When `useFallback` is `true`, or the platform asks for high contrast, the
button is drawn opaque without blur. Each glass button costs one backdrop
blur, so prefer a few over many in a scrolling list. Glass is most visible
over imagery or colourful content; check label contrast against your real
backgrounds.

### Quantity stepper

`TapformQuantityStepper` is controlled: it shows `value` and reports
changes through `onChanged`. Changes are clamped to `min` and `max`, and
each button is disabled at its limit. Holding a button repeats the change
(`enableLongPress`). `formatter` controls the displayed text, and
`variant`, `shape`, `size`, `buttonStyle`, `decrementIcon`,
`incrementIcon`, `spacing` and `decoration` style it. Invalid settings
(`step <= 0`, `min > max`, a value out of range) fail assertions in debug
builds.

## Text fields

`TapformTextField` is one widget with eleven input types, twelve visual
variants, five sizes and full `Form` integration. Nine specialised fields
build on the same styling (see [Specialised fields](#specialised-fields)).

```dart
final formKey = GlobalKey<FormState>();

Form(
  key: formKey,
  child: Column(
    children: [
      TapformTextField.email(
        label: 'Email',
        isRequired: true,
        validator: TapformValidators.email('Enter a valid email address'),
      ),
      TapformTextField.password(
        label: 'Password',
        showStrengthIndicator: true,
        validator: TapformValidators.minLength(8, 'Use at least 8 characters'),
      ),
      TapformTextField(
        label: 'Username',
        variant: TapformTextFieldVariant.filled,
        asyncValidator: api.checkUsername, // Future<String?> Function(String)
        validateOnChange: true,
      ),
      TapformTextField.currency(
        label: 'Price',
        currencyOptions: TapformCurrencyOptions.khr,
        onAmountChanged: (money) => price = money, // exact minor units
      ),
    ],
  ),
);

// Submit: runs the synchronous validators, then waits for every
// asynchronous one.
if (await TapformTextField.validateForm(formKey)) {
  formKey.currentState!.save();
}
```

### Input types

Pass `type:` or use the named constructor of the same name.

| Type | Behaviour |
|---|---|
| `text` | Single-line text |
| `email` | Email keyboard and autofill, whitespace removed, no autocorrect |
| `password` | Obscured, show/hide toggle, password autofill, optional strength meter (`showStrengthIndicator`, `strengthEstimator`, `strengthLabels`) |
| `search` | Search action and icon, clear button |
| `phone` | Phone keyboard, country selector (`TapformPhoneOptions`), formatting as you type (a leading trunk `0` is kept, a pasted `+` and dial code are removed), `onPhoneChanged` with a `TapformPhoneNumber` (`e164`); without a country, a full international number |
| `number` | `TapformNumberOptions`: decimals, negative numbers, grouping, separators; `onNumberChanged` |
| `currency` | `TapformCurrencyOptions` (`usd`, `khr`, `eur` or your own): symbol position, decimal digits, grouping; `onAmountChanged` with `TapformMoney` in integer minor units |
| `url` | URL keyboard; `normalizeUrl` adds `https://` on submit and focus loss |
| `percentage` | `TapformPercentageOptions`: range, decimals, `%` suffix; `onPercentageChanged` as percent or fraction |
| `multiline` | At least three lines, growing with content |
| `creditCard` | Digits grouped by brand, brand badge, `onCardBrandChanged`, optional masking when unfocused (`TapformCardOptions`) |

Each type's keyboard, input action, autofill hints and formatters can be
overridden with the matching parameter. Your `inputFormatters` run after the
type's formatters, and `initialValue` is formatted as if it had been typed.
Non-ASCII digits (Khmer, Arabic-Indic and others) are accepted and stored as
ASCII.

### Variants, sizes and shapes

| Variant | Look |
|---|---|
| `outlined` | Border with a notched floating label (default) |
| `filled` | Tinted background, no border |
| `underline` | Bottom border only |
| `borderless` | No border or fill |
| `rounded` | Soft fill and a light border, large radius |
| `pill` | Stadium-shaped fill |
| `floating` | Outlined, label always floats on focus or content |
| `gradient` | Gradient stroke (`borderGradient`), optionally rotating while focused |
| `shadow` | Raised surface with an elevation shadow |
| `glass` | Blurred translucent surface (`blurSigma`, `glassOpacity`, `glassTint`) with a solid fallback in high-contrast mode |
| `neumorphic` | Soft extruded surface with paired light and dark shadows, inset on focus |
| `minimal` | Label above, thin underline |

Sizes `extraSmall`, `small`, `medium`, `large` and `extraLarge` are 32, 40,
48, 56 and 64 dp tall, whatever the variant. Shapes are `square`,
`smallRounded` (4), `mediumRounded` (8), `largeRounded` (16), `extraRounded`
(24), `pill` and `squircle`; `borderRadius` sets any `BorderRadius`, and
`enabledBorder`, `focusedBorder`, `errorBorder`, `focusedErrorBorder` and
`disabledBorder` take any `InputBorder`. Fields smaller than 48 dp keep a
48 dp tap target.

### States and messages

A field is in one or more of these states, listed from lowest to highest
precedence: idle, filled, hovered, focused, loading, read-only, success,
warning, error, disabled. When two states style the same property, the later
one wins, so an error border stays red while focused and a disabled field
always looks disabled.

`errorText`, `warningText`, `successText` and `helperText` show below the
field, in that order of precedence, with an icon, so no state relies on
colour alone. Errors and warnings are announced by screen readers.
`isLoading` shows progress in the field; `showCounter` with `maxLength`
shows a counter that turns to the error colour at the limit.

### Validation

- `validator` and `isRequired` (with `requiredMessage`) run on `Form`
  validation, and also while typing with `validateOnChange` or when focus
  leaves with `validateOnFocusLost`.
- `asyncValidator` runs after the synchronous rules pass, debounced by
  `validationDebounce` (400 ms). A result for text that has since changed
  is discarded, a repeated request for the same text is shared, and an
  exception shows `asyncValidationFailedText` without being rethrown or
  logged.
- `TapformTextField.validateForm(formKey)` validates a whole form and waits
  for every asynchronous validator; `GlobalKey<TapformTextFieldState>`
  gives `validateAsync()`, `isValidating`, `errorText` and `clear()` for one
  field.
- `onValidationChanged` reports each change of the shown error.
- `TapformValidators` covers `required`, `email`, `minLength`, `maxLength`,
  `pattern`, `password`, `phone`, `integer`, `decimal`, `numberRange`,
  `currency`, `url`, `percentage`, `otp`, `pin`, `creditCard` (Luhn) and
  `matches`, combined with `compose`. `requiredValue` and `composeAll` work
  on any value type.

### Styling

`TapformTextFieldStyle` holds every visual property, including per-state
overrides:

```dart
TapformTextField(
  label: 'Coupon',
  style: TapformTextFieldStyle(
    shape: TapformTextFieldShape.largeRounded,
    backgroundColor: Colors.amber.withValues(alpha: 0.12),
    borderColor: Colors.amber.shade700,
    states: const {
      TapformFieldState.focused: TapformTextFieldStateStyle(borderWidth: 2),
      TapformFieldState.error: TapformTextFieldStateStyle(
        backgroundColor: Color(0x14B3261E),
      ),
    },
  ),
);
```

Each property is resolved separately, with later layers winning:

1. The package defaults for the variant and size.
2. Your app's `InputDecorationTheme` (text styles, padding and fill colour).
3. The theme's `TapformTextFieldThemeData.style`.
4. The theme's `sizes[size]`.
5. The theme's `variants[variant]`.
6. The field's `style`.
7. The field's own parameters (`borderColor`, `textStyle`, `shape` and so on).

A value for an active state wins over a base value from any layer.

**Ownership:** a `controller` or `focusNode` you pass in stays yours, and
the widget never disposes it. When you don't pass one, the widget creates
its own, restores its text with `restorationId`, and cleans it up. The
widget never logs or persists what is typed: `restorationId` is ignored for
password, credit card and obscured fields, so their text never reaches the
platform's saved state.

### Specialised fields

These fields take the same `variant`, `size`, `shape`, `style`, `motion`,
`label`, messages, `isRequired`, `enabled`, `focusNode` and form
parameters as `TapformTextField`, follow the same theme and work inside a
`Form`.

| Widget | Value | Highlights |
|---|---|---|
| `TapformDateField` | `DateTime` | Material date picker, `firstDate`/`lastDate`, `selectableDayPredicate`, optional typed input (`allowManualInput`) with range and format messages, clear button |
| `TapformTimeField` | `TimeOfDay` | Material time picker, 12- or 24-hour display (`use24HourFormat`, else the platform setting) |
| `TapformDropdownField<T>` | `T` / `List<T>` | `TapformDropdownItem`s with disabled items, subtitles and leading widgets; `.multiple` for multi-select; search, loading and empty states; full keyboard navigation |
| `TapformAutocompleteField<T>` | `String` text | Local or asynchronous `suggestionsBuilder`, debounced, with stale responses ignored and loading, empty and error states |
| `TapformTagsField<T>` | `List<T>` | Chips added with Enter or separators, removed with the chip button or Backspace, duplicates prevented, `maxTags`, suggestions, any tag type through `tagFromText` |
| `TapformFileField` | `List<TapformFile>` | You supply the picker (`TapformFilePicker`), so the package needs no plugin; extension, size and count limits with messages |
| `TapformOtpField` | `String` | 1–12 cells backed by one text input, so typing, paste, IME and SMS autofill (`AutofillHints.oneTimeCode`) all work; `onCompleted` |
| `TapformPinField` | `String` | Obscured cells, paste off by default, digits never exposed to screen readers |
| `TapformQuantityField` | `int` | Typed value plus decrement and increment buttons with hold-to-repeat and arrow keys, clamped to `min`/`max` |

```dart
TapformDropdownField<String>(
  label: 'Country',
  searchable: true,
  items: const [
    TapformDropdownItem(value: 'KH', label: 'Cambodia'),
    TapformDropdownItem(value: 'TH', label: 'Thailand'),
  ],
  onChanged: (code) => country = code,
);

TapformOtpField(
  label: 'Verification code',
  onCompleted: (code) => verify(code),
);

TapformFileField(
  label: 'Receipt',
  allowedExtensions: const ['pdf', 'jpg'],
  maxFileSize: 5 * 1024 * 1024,
  picker: (request) async {
    // Adapt any picker plugin, for example file_picker.
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: request.allowMultiple,
      withData: true,
    );
    return result?.files
        .map((f) => TapformFile(name: f.name, size: f.size, bytes: f.bytes))
        .toList();
  },
);
```

The dropdown, autocomplete and tags menus open below the field, or above
it when there's no room. They close with Escape or a tap outside, and you
move through options with the arrow keys and choose with Enter.

## Theming

Add a `TapformComponentsTheme` to your light and dark themes:

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: lightScheme,
    extensions: [
      TapformComponentsTheme(
        button: TapformButtonThemeData(
          style: const TapformButtonStyle(
            shape: TapformButtonShape.squircle,
            borderRadius: 14,
          ),
          sizes: const {
            TapformButtonSize.large: TapformButtonStyle(minHeight: 60),
          },
          variants: const {
            TapformButtonVariant.glass: TapformButtonStyle(
              glass: TapformGlassStyle(blurSigma: 20),
            ),
          },
          customVariants: {
            'danger': TapformButtonStyle(
              backgroundColor: lightScheme.error,
              foregroundColor: lightScheme.onError,
            ),
          },
          motion: const TapformButtonMotion(pressScale: 0.95),
        ),
        textField: TapformTextFieldThemeData(
          variant: TapformTextFieldVariant.filled,
          style: TapformTextFieldStyle(
            borderRadius: BorderRadius.circular(12),
          ),
          sizes: const {
            TapformTextFieldSize.large: TapformTextFieldStyle(
              textStyle: TextStyle(fontSize: 18),
            ),
          },
          motion: const TapformTextFieldMotion(enableErrorShake: false),
        ),
      ),
    ],
  ),
  darkTheme: /* same, with dark colours */,
);

TapformButton(label: 'Delete', customVariant: 'danger', onPressed: delete);
```

Each button property is resolved separately, and the first value found
wins:

1. The button's own `style`.
2. The `shape`, `gradient` and `glass` arguments of its constructor.
3. The theme's `customVariants[customVariant]`.
4. The theme's `variants[variant]`.
5. The theme's `sizes[size]`.
6. The theme's base `style`.
7. The package's size defaults (geometry and typography only).
8. Your app's Material button themes, then the Material 3 defaults from the
   `ColorScheme`.

You don't need to set any colour, because the defaults follow the
`ColorScheme`, in light and dark mode. Theme changes rebuild existing
controls, and `MaterialApp` animates between themes. To restyle one part of
a screen, wrap it in a `Theme` with a different extension.

## Motion

Buttons scale to 0.96 while pressed and animate colour, border, elevation
and loading changes, by default over 150 ms. `TapformButtonMotion` changes
`duration`, `curve`, `pressScale`, `enableAnimation` and
`enableHapticFeedback` (a light haptic tap on press; off by default), per
button (`motion:`) or in the theme. When the platform asks to reduce motion,
transitions are instant and the press and gradient animations are off.

Text fields animate border, fill, shadow, label and message changes, and
can show a focus glow, a short shake when validation fails, a rotating
gradient border while focused, an animated success check and a counter
pulse at the limit. `TapformTextFieldMotion` (or the `enableAnimation`,
`animationDuration`, `animationCurve`, `enableFocusGlow`,
`enableErrorShake` and `enableHapticFeedback` parameters) controls them per
field or in the theme. The shake runs only when validation produces an
error, never while typing. With reduced motion, all of these are off;
InputDecorator's own 167 ms border and label transition is the one
animation Flutter does not shorten.

## JSON styling

```dart
final theme = TapformComponentsTheme.fromJson(
  jsonDecode(remoteConfigString) as Map<String, Object?>,
);
```

```json
{
  "version": 1,
  "animationDurationMs": 200,
  "button": {
    "style": { "shape": "squircle", "borderRadius": 12, "padding": { "horizontal": 20, "vertical": 10 } },
    "sizes": { "large": { "minHeight": 60 } },
    "variants": {
      "primary": { "backgroundColor": "#1565C0" },
      "glass": { "glass": { "blurSigma": 18, "opacity": 0.3 } }
    },
    "customVariants": { "danger": { "backgroundColor": "#B3261E", "foregroundColor": "#FFFFFF" } },
    "motion": { "pressScale": 0.95, "durationMs": 180, "enableHapticFeedback": true }
  },
  "textField": {
    "variant": "outlined",
    "size": "medium",
    "style": {
      "shape": "largeRounded",
      "focusedBorderColor": "#1565C0",
      "states": { "error": { "borderWidth": 2 } }
    },
    "variants": { "glass": { "glass": { "blurSigma": 20 } } },
    "motion": { "enableErrorShake": false, "durationMs": 180 }
  }
}
```

- **Colours** are `#RGB`, `#RRGGBB` or `#AARRGGBB` strings.
- **Numbers** must be finite and within documented bounds.
- **`padding`** is a number, `{horizontal, vertical}` or
  `{left, top, right, bottom}`.
- **Text styles** accept `fontSize`, `fontWeight` (100–900),
  `letterSpacing`, `fontFamily` and `color`.
- **Enums** use their Dart names (`shape`, `iconPosition`, sizes,
  variants, text field states in `states`). `alignment`
  and `textAlign` are `start`, `center` or `end`.
- **Text field `borderRadius`** is a number or
  `{topLeft, topRight, bottomLeft, bottomRight}`.
- **Dart only:** gradients, custom shadows, custom shapes, custom
  `InputBorder`s and the glass border gradient can't be described in JSON.

Parsing is strict. Unknown keys, wrong types and out-of-range values throw
a `TapformStyleFormatException` (a `FormatException`) that includes the
JSON path, for example `$.button.customVariants.danger.backgroundColor`,
and nothing from an invalid document is applied. JSON can't supply
callbacks, widgets or any other code. `toJson()` writes the same format.

## Accessibility

- The interactive area is at least 48×48 on every platform, including
  desktop, unless you opt out with `tapTargetSize`.
- A focused button draws a 2-pixel ring in its foreground colour, so focus
  is shown by shape as well as colour.
- Icon-only buttons require a `semanticLabel`. The stepper's buttons and
  value have their own labels, and value changes are announced.
- The loading state is announced as the button's value, and every
  screen-reader string can be overridden (`loadingSemanticLabel`,
  `clearButtonSemanticLabel`, the stepper's labels and so on).
- Buttons respond to Tab, Enter and Space, and keep focus while loading.
- When the platform asks to reduce motion, transitions are instant; when it
  asks for high contrast, glass buttons become opaque.
- Labels wrap instead of overflowing at large text sizes, and layouts
  mirror in right-to-left languages.
- Text fields keep a 48 dp tap target at every size, mark required fields
  for screen readers as well as visually, announce errors and warnings, and
  show validation states with an icon and text, not colour alone. Every
  English string (required message, clear and password labels, strength
  labels, async failure text, field-specific messages) is a parameter, so
  apps can localise without `intl`. Khmer, other complex scripts and IMEs
  work as in Flutter's `TextField`.
- The default colours pass Flutter's contrast guideline in light and dark
  mode. If you set custom colours, or place glass buttons over busy
  backgrounds, checking their contrast is up to you.

## Migrating from earlier development builds

If you used a development build of this package before 0.0.1:

| Before | Now |
|---|---|
| `TapformButtonVariant.filled` | `TapformButtonVariant.primary` (or `TapformButton.primary`) |
| `TapformButtonVariant.icon` | Removed: use `TapformButton.icon`, which now takes any `variant` |
| Sizes `small` 32 / `medium` 40 / `large` 56 | `extraSmall` 32 / `small` 40 / `medium` 48 / `large` 56 / `extraLarge` 64 |
| `expand: true` | `isFullWidth: true` |
| `TapformComponentsTheme(button:, buttonSizes:, buttonVariants:, customButtonVariants:)` | `TapformComponentsTheme(button: TapformButtonThemeData(style:, sizes:, variants:, customVariants:))` |
| JSON `button`, `buttonSizes`, `buttonVariants`, `customButtonVariants` | JSON `button.style`, `button.sizes`, `button.variants`, `button.customVariants` |
| `loadingSemanticLabel` defaulted to `'Loading'` | Defaults to `loadingText`, then `'Loading'` |
| Desktop buttons followed `VisualDensity.compact` and shrink-wrapped tap targets | Sizes are exact and tap targets are 48×48 on every platform |
| `TapformTextFieldType.standard` / `.numeric` | `.text` / `.number`; `allowDecimal` and `allowNegative` moved to `numberOptions: TapformNumberOptions(...)` |
| `hint:` | `hintText:` |
| `TapformComponentsTheme(textField: TapformTextFieldStyle(...))` | `TapformComponentsTheme(textField: TapformTextFieldThemeData(style: TapformTextFieldStyle(...)))` |
| `TapformTextFieldStyle.borderType` / `TapformInputBorderType` | `variant:` (`outlined`, `underline`, `borderless` …) or a custom `InputBorder` |
| `TapformTextFieldStyle(borderRadius: 12)` | `borderRadius: BorderRadius.circular(12)` or `shape:` |
| `fillColor` / `disabledFillColor` | `backgroundColor` / `disabledBackgroundColor` |
| `hasBorderConfiguration` | Removed: the field always draws its variant's border |
| JSON `textField: {borderType, borderRadius, …}` | JSON `textField: {variant, size, style, sizes, variants, motion}` |
| Helper and error text inside the `InputDecoration` | Rendered below the field by the package, with icons and success and warning states |

## Limitations

- The visuals are Material 3 with iOS-inspired glass; there's no full
  Cupertino styling.
- The glass effect needs backdrop blur support; it is drawn by Flutter on
  every platform, but blur is comparatively expensive on low-end devices.
- Custom `shadows` are not drawn for icon-only buttons; use `elevation`.
- Number, currency and percentage fields use the separators you configure
  (default `.` decimal and `,` grouping); there's no locale lookup, because
  the package doesn't depend on `intl`.
- InputDecorator's 167 ms border and label transition ignores reduced
  motion; everything the package animates itself respects it.
- Extra-small and small fields with a label floating inside a non-outlined
  border grow by a few dp to fit the label; use `labelPlacement: above` or
  an outlined variant to keep the exact size. Pill and squircle outlined
  fields float the label inside the border, without a notch.
- The clear and password buttons inside extra-small and small fields are
  smaller than 48 dp, although the field itself keeps a 48 dp target.
- A form reset leaves the autocomplete field's text as it was at its last
  build, as `TextFormField` does with a controller, rather than restoring
  `initialValue`.
- In the tags field, Backspace removes the last tag only with a hardware
  keyboard; many soft keyboards send no key for Backspace in an empty
  field. The chip's remove button always works.
- The dropdown menu builds every item, so very long item lists (thousands)
  should use the autocomplete field instead.
- File chips' remove buttons are 32 dp, below the 48 dp target.
- One-time codes autofill through the platform keyboard
  (`AutofillHints.oneTimeCode`); reading SMS directly on Android (SMS
  Retriever) needs a platform plugin and is not included.
- JSON colours are treated as sRGB. Only the curves `linear`, `easeIn`,
  `easeOut`, `easeInOut`, `easeOutCubic`, `fastOutSlowIn` and
  `easeOutBack`, and the font weights `w100`–`w900`, can be written to
  JSON.
- The default English accessibility strings must be overridden per widget
  to localise them.

## Example

The [example](example/) app is an interactive gallery: a button playground
with every type, size, shape, colour, radius, loading, motion, gradient and
glass control, a live preview with copyable code, a showcase of all types,
a light/dark toggle, a text field playground (variant, type, size, shape,
states, messages and motion, with generated code), galleries of every
variant, input type, state and size, the specialised fields, practical
forms (registration, login, search, OTP, PIN, profile, product, payment
with fictional values and dynamic validation) and a runtime JSON theme
editor. It adapts to phone and desktop widths.

```bash
cd example && flutter run
```

## License

MIT. See [LICENSE](LICENSE).
