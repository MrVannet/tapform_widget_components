# tapform_widget_components

Lightweight, themeable **Button** and **TextField** components for Flutter.
They come with nine button types, a quantity stepper, safe async actions,
input presets, validation, light/dark mode, a motion system, central
theming and optional JSON styling, and they have no third-party
dependencies.

The components wrap Flutter's Material widgets (`FilledButton`,
`OutlinedButton`, `TextButton`, `IconButton`, `TextFormField`). You keep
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
- **`TapformTextField`** with standard, email, password, search, numeric
  and multiline presets, `Form` validation, a clear button, a password
  toggle and a debounced change callback.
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
      ref: main # pin a release tag or commit for reproducible builds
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

```dart
final formKey = GlobalKey<FormState>();

Form(
  key: formKey,
  child: Column(
    children: [
      TapformTextField(
        type: TapformTextFieldType.email,
        label: 'Email',
        validator: TapformValidators.compose([
          TapformValidators.required('Enter your email'),
          TapformValidators.email('Enter a valid email address'),
        ]),
      ),
      TapformTextField(
        type: TapformTextFieldType.password,
        label: 'Password',
        validator: TapformValidators.minLength(8, 'Use at least 8 characters'),
      ),
      TapformTextField(
        type: TapformTextFieldType.search,
        hint: 'Search',
        onDebouncedChanged: search, // fires 300 ms after typing stops
      ),
      TapformTextField(
        type: TapformTextFieldType.numeric,
        label: 'Amount',
        allowDecimal: true,
      ),
    ],
  ),
)
```

| Preset | Behaviour |
|---|---|
| `standard` | Single-line text |
| `email` | Email keyboard and autofill, whitespace removed, no autocorrect |
| `password` | Obscured, with a show/hide toggle and password autofill |
| `search` | Search action and icon, clear button |
| `numeric` | Digits only; `allowNegative` permits a leading `-`, `allowDecimal` one decimal separator (`.` or `,`, stored as `.`) |
| `multiline` | At least three lines, growing with content |

Each preset setting can be overridden with the matching parameter
(`keyboardType`, `textInputAction`, `autofillHints`, `maxLines` and so on).
Your `inputFormatters` run after the preset's formatters. `errorText` shows
an error regardless of the validator, for example one returned by a server.

**Ownership:** a `controller` or `focusNode` you pass in stays yours, and
the widget never disposes it. When you don't pass one, the widget creates
its own and cleans it up.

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
        textField: const TapformTextFieldStyle(
          borderType: TapformInputBorderType.outline,
          borderRadius: 12,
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
  "textField": { "borderType": "outline", "borderRadius": 12, "focusedBorderColor": "#1565C0" }
}
```

- **Colours** are `#RGB`, `#RRGGBB` or `#AARRGGBB` strings.
- **Numbers** must be finite and within documented bounds.
- **`padding`** is a number, `{horizontal, vertical}` or
  `{left, top, right, bottom}`.
- **Text styles** accept `fontSize`, `fontWeight` (100–900),
  `letterSpacing`, `fontFamily` and `color`.
- **Enums** use their Dart names (`shape`, `iconPosition`, sizes,
  variants). `alignment`
  and `textAlign` are `start`, `center` or `end`.
- **Dart only:** gradients, custom shadows, custom shapes and the glass
  border gradient can't be described in JSON.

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

## Limitations

- The visuals are Material 3 with iOS-inspired glass; there's no full
  Cupertino styling.
- The glass effect needs backdrop blur support; it is drawn by Flutter on
  every platform, but blur is comparatively expensive on low-end devices.
- Custom `shadows` are not drawn for icon-only buttons; use `elevation`.
- The numeric preset accepts `.` or `,` as the decimal separator and always
  stores `.`. When a pasted number mixes both, as in `1,234.56` or
  `1.234,56`, the last one is the decimal separator. A number with only
  one kind of separator, such as `1,234`, is read as a decimal (`1.234`).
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
a light/dark toggle, text field presets, a validated form and a runtime
JSON theme editor. It adapts to phone and desktop widths.

```bash
cd example && flutter run
```

## License

MIT. See [LICENSE](LICENSE).
