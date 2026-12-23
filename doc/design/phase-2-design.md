# sso_widget_components — Phase 2: Design

| Item | Value |
|---|---|
| Phase | 2 — Design (awaiting approval) |
| Date | 2026-12-19 |
| Inputs | Approved [Phase 1 requirements](../requirements/phase-1-requirements.md) §10, skills `package-architecture`, `button-development`, `textfield-development`, `dynamic-styling`, `motion-accessibility`, `testing-quality` |
| Evidence | The behaviour of Flutter 3.47.5 framework source was checked locally (see §1.2) |

---

## 1. Key design decisions

### 1.1 Decisions
| ID | Decision | Rationale |
|---|---|---|
| D1 | **Wrap Material widgets; don't reimplement them.** `SsoButton` renders `FilledButton`, `OutlinedButton`, `TextButton` or `IconButton`. `SsoTextField` renders `TextFormField`. | Gives native ink, hover, focus, keyboard, semantics, platform text editing and `Form` integration with the least code. |
| D2 | **Use Material itself as the fallback layer.** The package converts a resolved style into a Material `ButtonStyle` or `InputDecoration`, and leaves unset properties `null`. | Unset properties then come from the app's `FilledButtonTheme`, `InputDecorationTheme` and so on, then from M3 defaults. That makes light/dark mode free, and the package hard-codes no colours. |
| D3 | **A single `ThemeExtension`, `SsoComponentsTheme`, with no custom provider widget.** | `MaterialApp.theme`/`darkTheme` and `AnimatedTheme` already handle runtime switching and lerp transitions. Local overrides use `Theme(data: …copyWith(extensions: …))`. |
| D4 | **Styles are flat and JSON-friendly**, with explicit per-state colour fields instead of `WidgetStateProperty`. | They map directly to the JSON schema, are easy to merge, and keep the public API small. |
| D5 | **A loading button stays enabled and focusable.** Presses are ignored internally, and the loading state is announced. *This changes AC-03.3; see §9.* | A disabled Material button cannot take focus (`button_style_button.dart:562`: `canRequestFocus: widget.enabled`). A keyboard user would lose focus every time they submit. |
| D6 | **Minimum supported versions: Flutter 3.27.0 / Dart 3.6.0.** | 3.27 is the first version with `Color.toARGB32()`/`withValues()`. The older `Color.value` and `withOpacity` are deprecated in 3.47 and would trigger analyzer warnings. Everything else we need predates it: `WidgetState` (3.22) and `FormField.forceErrorText` (3.24). No language features newer than Dart 3.6 will be used. |
| D7 | **Fail-fast strict JSON.** The first error raises `SsoStyleFormatException` (a `FormatException`) with the JSON path. | Approved Q10. Callers can catch it as a plain `FormatException`. |
| D8 | **No new runtime dependencies.** One optional dev dependency, `leak_tracker_flutter_testing`, is requested in §10. | NFR-01. |

### 1.2 Flutter behaviour checked locally (3.47.5 source)
- `ButtonStyleButton` resolves each property as `widgetValue ?? themeValue ?? defaultValue`. If our `WidgetStateProperty` returns `null` for a state, that state falls back to the theme and then to M3 defaults. D2 depends on this.
- M3 `IconButton` is a `ButtonStyleButton`, so the same rule applies to it.
- `FormField.forceErrorText` exists and overrides the validator's message, which implements FR-T-04.
- `ChangeNotifier.removeListener` is allowed after `dispose`, so a controller swap in `didUpdateWidget` is safe.
- The Material library is still part of the SDK in 3.47.5, so risk R10 doesn't apply now.
- **Not yet verified:** the same behaviour on Flutter 3.27. Only 3.47.5 and an fvm copy of 3.44.0 are installed locally. Verification is planned through a CI matrix (§8.4), or locally if you approve installing 3.27 with fvm (§10).

---

## 2. Folder tree

```
lib/
  sso_widget_components.dart           # the only public library (barrel, explicit `show` lists)
  src/
    button/
      sso_button.dart                  # SsoButton, SsoButtonVariant, SsoButtonSize
      sso_button_style.dart            # SsoButtonStyle (+ JSON)
      button_size_tokens.dart          # internal: default size tokens
      button_style_adapter.dart        # internal: SsoButtonStyle -> Material ButtonStyle
    text_field/
      sso_text_field.dart              # SsoTextField, SsoTextFieldType
      sso_text_field_style.dart        # SsoTextFieldStyle, SsoInputBorderType (+ JSON)
      sso_validators.dart              # SsoValidators
      text_field_presets.dart          # internal: preset table
      numeric_text_input_formatter.dart# internal
    theme/
      sso_components_theme.dart        # SsoComponentsTheme (ThemeExtension, + JSON)
    config/
      sso_style_format_exception.dart  # SsoStyleFormatException
      json_reader.dart                 # internal: path-tracking typed reads, colour/number parsing
example/                               # Flutter app (flutter create), gallery — Sprint 4
test/
  button/  text_field/  theme/  config/  accessibility/  helpers/
doc/requirements/, doc/design/         # excluded from the pub archive via .pubignore (Phase 5)
```

**Public symbols (12):** `SsoButton`, `SsoButtonVariant`, `SsoButtonSize`, `SsoButtonStyle`, `SsoTextField`, `SsoTextFieldType`, `SsoTextFieldStyle`, `SsoInputBorderType`, `SsoValidators`, `SsoComponentsTheme`, `SsoStyleFormatException`, and the typedef `SsoErrorCallback`.

---

## 3. Style model

### 3.1 Shared semantics (both style types)
- All fields are `final` and nullable, and the class is annotated `@immutable`. A `null` field means **inherit**: from the next layer down, and finally from Material.
- `copyWith(...)` replaces the fields you pass. It **cannot set a field back to null**. To clear a field, construct a new style. This will be documented.
- `a.merge(b)` gives a new style in which each non-null field of `b` wins. `a.merge(null)` returns `a`. `textStyle` is merged with `TextStyle.merge`.
- `static lerp(a, b, t)` interpolates colours and doubles, uses `EdgeInsets.lerp` and `TextStyle.lerp`, and switches discrete values at `t < 0.5`.
- `==` and `hashCode` compare all fields.
- `fromJson` and `toJson` are described in §6.

### 3.2 `SsoButtonStyle`
| Field | Type | Maps to (Material `ButtonStyle`) |
|---|---|---|
| `backgroundColor` | `Color?` | `backgroundColor` (enabled states) |
| `foregroundColor` | `Color?` | `foregroundColor` and `iconColor` (enabled), plus the loading indicator |
| `disabledBackgroundColor` | `Color?` | `backgroundColor` (disabled) |
| `disabledForegroundColor` | `Color?` | `foregroundColor` and `iconColor` (disabled) |
| `overlayColor` | `Color?` | `overlayColor`: hovered 8%, focused 10%, pressed 10% (M3 opacities) |
| `borderColor` | `Color?` | `side` colour. A side is drawn when this or `borderWidth` is set. |
| `borderWidth` | `double?` | `side` width |
| `borderRadius` | `double?` | `shape` = `RoundedRectangleBorder(BorderRadius.circular(r))` |
| `padding` | `EdgeInsets?` | `padding` |
| `minHeight` | `double?` | `minimumSize.height` |
| `minWidth` | `double?` | `minimumSize.width` |
| `iconSize` | `double?` | `iconSize`, and the loading indicator size |
| `iconSpacing` | `double?` | the gap between icon and label (handled by the package layout) |
| `elevation` | `double?` | `elevation` (enabled) |
| `textStyle` | `TextStyle?` | `textStyle` |

### 3.3 `SsoTextFieldStyle`
| Field | Type | Maps to (`InputDecoration` / `TextFormField`) |
|---|---|---|
| `borderType` | `SsoInputBorderType?` (`outline`, `underline`, `none`) | Which border class is used. If border colours or widths are set and this is null, `outline` is used. |
| `borderRadius` | `double?` | outline radius |
| `borderColor` | `Color?` | `enabledBorder` |
| `focusedBorderColor` | `Color?` | `focusedBorder` |
| `errorColor` | `Color?` | `errorBorder`, `focusedErrorBorder` and `errorStyle.color` |
| `disabledBorderColor` | `Color?` | `disabledBorder` |
| `borderWidth` / `focusedBorderWidth` | `double?` | border side widths |
| `fillColor` / `disabledFillColor` | `Color?` | `filled: true` plus `fillColor`. The disabled colour is applied when `enabled == false`. |
| `contentPadding` | `EdgeInsets?` | `contentPadding` |
| `textStyle` | `TextStyle?` | `TextFormField.style` |
| `labelStyle` / `hintStyle` / `helperStyle` | `TextStyle?` | decoration styles |
| `iconColor` | `Color?` | `prefixIconColor` and `suffixIconColor` |
| `cursorColor` | `Color?` | `cursorColor` |

If every border-related field is null, no border is created, and `InputDecorationTheme` and M3 defaults apply in full (D2).

### 3.4 `SsoComponentsTheme extends ThemeExtension<SsoComponentsTheme>`
| Field | Type | Default |
|---|---|---|
| `button` | `SsoButtonStyle?` | `null` |
| `buttonSizes` | `Map<SsoButtonSize, SsoButtonStyle>` | `{}` (the package size tokens still apply underneath) |
| `buttonVariants` | `Map<SsoButtonVariant, SsoButtonStyle>` | `{}` |
| `customButtonVariants` | `Map<String, SsoButtonStyle>` | `{}` |
| `textField` | `SsoTextFieldStyle?` | `null` |
| `animationDuration` | `Duration?` | 150 ms when null |
| `animationCurve` | `Curve?` | `Curves.easeInOut` when null |

- `static SsoComponentsTheme of(BuildContext context)` returns `Theme.of(context).extension<SsoComponentsTheme>() ?? const SsoComponentsTheme()`. It never returns null, and it registers a dependency on `Theme`, so changing the theme rebuilds the controls (AC-08.1).
- `lerp` interpolates the maps key by key. A key missing on one side counts as `null` and is merged in at `t ≥ 0.5`. As a result, `AnimatedTheme` (inside `MaterialApp`) animates light-to-dark changes smoothly.
- `copyWith`, `==` and `hashCode` compare maps by content.

### 3.5 Resolution algorithm (FR-S-03)
Button. Each `merge` lets later non-null values win:

```
resolved = sizeTokens(size)                        // package fallback: geometry only, no colours
    .merge(theme.button)
    .merge(theme.buttonSizes[size])
    .merge(theme.buttonVariants[variant])
    .merge(theme.customButtonVariants[customVariant])   // debug assert if name unknown; release: skipped
    .merge(widget.style)
→ ButtonStyleAdapter.toMaterial(resolved, loading:)    // null fields stay null
→ Material: widget style ?? FilledButtonTheme/... ?? M3 defaults (from ColorScheme → light/dark)
```

Text field: `theme.textField.merge(widget.style)` → `InputDecoration` + `TextFormField` arguments → `InputDecorationTheme` → M3 defaults.

The order is **widget override > custom variant > variant > size > base > package size tokens > Material component theme > M3 defaults**. Resolution is O(fields) once per build, and no extra caching is needed (NFR-04).

### 3.6 Package size tokens (geometry only)
| Size | `minHeight` | horizontal `padding` | `iconSize` | label `textStyle` | Icon-only visual size |
|---|---|---|---|---|---|
| `small` | 32 | 12 | 16 | `textTheme.labelMedium` | 32 |
| `medium` | 40 | 24 | 18 | `textTheme.labelLarge` (M3 default) | 40 |
| `large` | 56 | 32 | 24 | `textTheme.titleMedium` | 48 |

`iconSpacing` defaults to 8. The tap target stays at 48×48 dp for every size through Material's `MaterialTapTargetSize.padded` (FR-M-05).

---

## 4. `SsoButton`

### 4.1 Public API
```dart
typedef SsoErrorCallback = void Function(Object error, StackTrace stackTrace);

enum SsoButtonVariant { filled, outlined, text, icon }
enum SsoButtonSize { small, medium, large }

class SsoButton extends StatefulWidget {
  /// Text/child button. [variant] must not be [SsoButtonVariant.icon] (use [SsoButton.icon]).
  const SsoButton({
    super.key,
    required FutureOr<void> Function()? onPressed, // null => disabled
    String? label,                                 // exactly one of label/child (assert)
    Widget? child,
    SsoButtonVariant variant = SsoButtonVariant.filled,
    String? customVariant,                         // name in theme.customButtonVariants
    SsoButtonSize size = SsoButtonSize.medium,
    Widget? leadingIcon,
    Widget? trailingIcon,
    bool? isLoading,                               // non-null => controlled visual loading
    SsoErrorCallback? onError,
    bool expand = false,                           // full available width
    SsoButtonStyle? style,
    String? semanticLabel,                         // overrides label for screen readers
    String loadingSemanticLabel = 'Loading',
    FocusNode? focusNode,                          // caller-owned; never disposed
    bool autofocus = false,
  });

  /// Icon-only button. [semanticLabel] is required at compile time (AC-03.2).
  const SsoButton.icon({
    super.key,
    required FutureOr<void> Function()? onPressed,
    required Widget icon,
    required String semanticLabel,
    String? tooltip,
    String? customVariant,
    SsoButtonSize size = SsoButtonSize.medium,
    bool? isLoading,
    SsoErrorCallback? onError,
    SsoButtonStyle? style,
    String loadingSemanticLabel = 'Loading',
    FocusNode? focusNode,
    bool autofocus = false,
  });
}
```
A `void Function()` callback can be passed where `FutureOr<void> Function()?` is expected, so synchronous callbacks need no wrapping.

### 4.2 Press and loading state machine
```
            press (enabled, not busy)
 idle ───────────────────────────────▶ running (internal _inFlight = true)
  ▲                                       │ result is not a Future → finish synchronously
  │       finally: if mounted setState    │ result is a Future     → await
  └───────────────────────────────────────┘ success | error
```
- **busy** = `isLoading == true || _inFlight`. While busy, every activation (tap, Enter/Space, semantic tap) is ignored and `onPressed` is not called (FR-B-06, AC-02.4).
- **Visual loading** = `isLoading ?? _inFlight`. A controlled `isLoading: false` hides the indicator, but a press is still ignored while the button's own Future is in flight. Duplicate-submit prevention therefore never depends on the caller.
- The call is wrapped in `try`/`catch`/`finally`, which handles synchronous throws and async errors identically:
  - error → `onError(e, st)` if provided, otherwise `FlutterError.reportError(FlutterErrorDetails(exception: e, stack: st, library: 'sso_widget_components', context: ErrorDescription('while running SsoButton.onPressed')))`;
  - `finally` → `_inFlight = false`, with `setState` only `if (mounted)`. `onError` still fires after unmount, which will be documented (AC-02.3).
- **Disabled** (`onPressed == null`) is passed straight to Material: disabled colours, no focus, and semantics report disabled (AC-01.3).
- **Loading presentation** (D5): the Material button keeps a non-null `onPressed` (a guarded no-op), so focus is kept and Material colours don't change. The content is wrapped in a `Stack`, in which the label/icons sit inside `Visibility(visible: false, maintainSize/State/Animation/Semantics: true)` and a centred `CircularProgressIndicator` (size `iconSize`, colour `foregroundColor` or inherited) sits on top. This keeps the size stable (FR-B-12). Semantics reads the label followed by `loadingSemanticLabel` ("Submit, Loading"). The swap animates with `AnimatedSwitcher` (§7).

### 4.3 Layout
- `Row(mainAxisSize: min)` containing `[leadingIcon, gap, Flexible(Text(label)), gap, trailingIcon]`. The label **wraps** instead of truncating (`softWrap: true`), so large text grows the height and never overflows (FR-M-06).
- `expand: true` wraps the button in `SizedBox(width: double.infinity)`. This requires bounded width. Inside a `Row`, put the button inside `Expanded`; that will be documented.
- The default constructor rejects `variant == SsoButtonVariant.icon` with an assert. `SsoButton.icon` renders `IconButton` and applies the `buttonVariants[icon]` theme entry.

---

## 5. `SsoTextField`

### 5.1 Public API
```dart
enum SsoTextFieldType { standard, email, password, search, numeric, multiline }

class SsoTextField extends StatefulWidget {
  const SsoTextField({
    super.key,
    SsoTextFieldType type = SsoTextFieldType.standard,
    TextEditingController? controller,       // caller-owned; never disposed by package
    FocusNode? focusNode,                    // caller-owned; never disposed by package
    String? initialValue,                    // assert: not with controller
    String? label, String? hint, String? helperText,
    String? errorText,                       // → FormField.forceErrorText (wins over validator)
    FormFieldValidator<String>? validator,
    AutovalidateMode? autovalidateMode,
    List<TextInputFormatter>? inputFormatters, // appended AFTER preset formatters
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    FormFieldSetter<String>? onSaved,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    bool? showClearButton,                   // null => preset default (search: true, else false)
    bool allowDecimal = false,               // numeric preset only
    bool allowNegative = false,              // numeric preset only
    bool enabled = true, bool readOnly = false,
    Widget? prefixIcon, Widget? suffixIcon,
    int? maxLength, int? minLines, int? maxLines,
    TextInputAction? textInputAction,        // null => preset default
    TextInputType? keyboardType,             // null => preset default
    Iterable<String>? autofillHints,         // null => preset default
    SsoTextFieldStyle? style,
    String clearButtonSemanticLabel = 'Clear text',
    String showPasswordSemanticLabel = 'Show password',
    String hidePasswordSemanticLabel = 'Hide password',
    bool autofocus = false,
  });
}
```

### 5.2 Preset table (all values can be overridden through parameters)
| Type | Keyboard | Action | Autofill | Obscure | Autocorrect / suggestions | Lines | Default formatters | Extras |
|---|---|---|---|---|---|---|---|---|
| standard | `text` | `next` | — | no | yes / yes | 1 | — | — |
| email | `emailAddress` | `next` | `email` | no | no / no | 1 | deny whitespace | — |
| password | `visiblePassword` | `done` | `password` | **yes** | no / no | 1 | — | visibility toggle |
| search | `text` | `search` | — | no | yes / yes | 1 | — | search prefix icon, clear on by default |
| numeric | `numberWithOptions(decimal, signed)` | `done` | — | no | no / no | 1 | internal numeric formatter | — |
| multiline | `multiline` | `newline` | — | no | yes / yes | min 3, max null (grows) | — | — |

**Numeric formatter (internal):** removes every character except digits, plus `-` when `allowNegative` and `.` when `allowDecimal`. It keeps at most one leading `-` and one `.`. "12a3" becomes "123" (AC-04.3). Locale decimal commas are not supported in 0.0.1, and this will be documented as a limitation.

### 5.3 Resource ownership and lifecycle
| Event | Controller | FocusNode | Debounce timer |
|---|---|---|---|
| `initState` | If `widget.controller == null`, create an internal one seeded with `initialValue`. | If `widget.focusNode == null`, create an internal one. | none |
| `didUpdateWidget`: external → `null` | Create an internal controller holding a copy of the old external `value` (text, selection, composing preserved). | Create an internal node. | Cancel. |
| `didUpdateWidget`: `null` → external | Dispose the internal controller. The new external one is used as is. | Dispose the internal node. | Cancel. |
| `didUpdateWidget`: external A → B | Nothing is disposed. | Nothing is disposed. | Cancel. |
| `didUpdateWidget`: `debounceDuration` or `onDebouncedChanged` changes | — | — | Cancel; the pending value is dropped. |
| `dispose` | Dispose the internal controller only. | Dispose the internal node only. | Cancel. |

External resources are never disposed (AC-06.1). Leak tracking verifies internal ones (AC-06.2, §10).

### 5.4 Behaviour
- **onChanged pipeline (user edits):** `widget.onChanged(v)` runs, then, if `onDebouncedChanged != null`, `_timer?.cancel(); _timer = Timer(debounceDuration, () => onDebouncedChanged(latest))`. Programmatic changes the caller makes to their own controller don't fire `onChanged`, which matches Flutter's standard behaviour and will be documented.
- **Clear button:** shown when `showClearButton && enabled && !readOnly && text.isNotEmpty`. A `ValueListenableBuilder` on the controller rebuilds only the suffix. On press: `controller.clear()`, then the onChanged pipeline with `''` runs manually, and focus is requested back to the field (AC-05.2).
- **Password toggle:** a stateful `_obscured` flag, with an `IconButton` whose tooltip and semantic label switch between "Show password" and "Hide password" (AC-05.1).
- **Suffix composition:** `Row(mainAxisSize: min)` of `[clear?, passwordToggle?, widget.suffixIcon?]`.
- **Errors:** the validator runs through `TextFormField`. `errorText` is passed as `forceErrorText` (FR-T-04).
- **Sensitive input:** the package never logs values (FR-T-11).

### 5.5 `SsoValidators` (static, pure; messages are required)
```dart
abstract final class SsoValidators {
  static FormFieldValidator<String> required(String message);             // trims whitespace
  static FormFieldValidator<String> email(String message);                // pragmatic regex, empty => valid
  static FormFieldValidator<String> minLength(int length, String message); // empty => valid
  static FormFieldValidator<String> maxLength(int length, String message);
  static FormFieldValidator<String> pattern(RegExp pattern, String message);
  static FormFieldValidator<String> compose(List<FormFieldValidator<String>> validators); // first error wins
}
```
Every validator except `required` treats empty input as valid, so you combine them with `compose([required(...), email(...)])`. `abstract final class` needs Dart 3.0, which the 3.6 floor covers.

---

## 6. JSON style configuration (schema v1)

### 6.1 API
```dart
factory SsoComponentsTheme.fromJson(Map<String, Object?> json); // throws SsoStyleFormatException
Map<String, Object?> toJson();
factory SsoButtonStyle.fromJson(Map<String, Object?> json);     // same rules, path root '$'
Map<String, Object?> toJson();
factory SsoTextFieldStyle.fromJson(Map<String, Object?> json);
Map<String, Object?> toJson();

class SsoStyleFormatException extends FormatException {
  final String path;   // e.g. r'$.customButtonVariants.danger.backgroundColor'
  // message: '<reason>' ; toString(): 'SsoStyleFormatException at <path>: <reason>'
}
```

### 6.2 Schema
```jsonc
{
  "version": 1,                       // optional; if present must equal 1
  "animationDurationMs": 150,         // int 0–2000
  "animationCurve": "easeInOut",      // linear | easeIn | easeOut | easeInOut | fastOutSlowIn
  "button":       { /* ButtonStyle */ },
  "buttonSizes":    { "small": {…}, "medium": {…}, "large": {…} },
  "buttonVariants": { "filled": {…}, "outlined": {…}, "text": {…}, "icon": {…} },
  "customButtonVariants": { "danger": { /* ButtonStyle */ } },
  "textField":    { /* TextFieldStyle */ }
}
```

| Value kind | Accepted | Bounds |
|---|---|---|
| Colour | `"#RGB"`, `"#RRGGBB"`, `"#AARRGGBB"` (case-insensitive) | Interpreted as sRGB |
| Length (`borderWidth`, `focusedBorderWidth`, `iconSpacing`, `elevation`) | JSON number, finite | 0–100 |
| Length (`borderRadius`, `minHeight`, `minWidth`, padding sides) | JSON number, finite | 0–1000 |
| `iconSize`, `textStyle.fontSize` | JSON number, finite | 1–200 |
| `padding` / `contentPadding` | number (all sides), `{"horizontal","vertical"}`, or `{"left","top","right","bottom"}` (missing sides = 0) | as above |
| `textStyle` (and label/hint/helper styles) | object with `fontSize`, `fontWeight` (100–900, step 100), `letterSpacing` (−100–100), `fontFamily` (string ≤ 100 chars), `color` | — |
| `borderType` | `"outline"`, `"underline"`, `"none"` | — |
| Custom variant name | `^[A-Za-z][A-Za-z0-9_-]{0,63}$` | at most 64 entries |

**Rules:** the root must be a JSON object. Unknown keys **throw**, and that includes keys that look like code, such as `"onPressed"` (AC-10.3). Wrong types throw: `bool` is not a number, and a string is not a number. NaN and ±Infinity throw. Parsing stops at the first error and nothing is returned (AC-10.2). `toJson` emits a canonical form: `#AARRGGBB` colours, padding as an LTRB object, null fields omitted, and `"version": 1`. `fromJson(x.toJson()) == x` holds for any value constructed from JSON-representable fields (AC-10.1). Dart-only values such as non-sRGB colours or arbitrary `Curve`s are documented as not round-trippable. `toJson` throws `UnsupportedError` for a `Curve` outside the allowlist.

---

## 7. Motion and accessibility
| Concern | Design |
|---|---|
| Durations | `theme.animationDuration` (150 ms by default) and `animationCurve`. When `MediaQuery.disableAnimationsOf(context)` is true, the effective duration is `Duration.zero` (FR-M-02, AC-11.1). |
| Button | Material's own state-layer and colour transitions (`ButtonStyle.animationDuration` is set to the effective duration). The loading swap uses `AnimatedSwitcher` (fade). No `AnimationController`s are owned by the package. |
| Text field | Material's `InputDecorator` animations (label float, border). The clear and toggle appearance uses `AnimatedSwitcher`. |
| Semantics | Material's button semantics. The icon-only label is required. Loading appends `loadingSemanticLabel`. Text fields expose label, hint, error and obscured state through Material. The toggle and clear buttons have labels. |
| Keyboard | Material focus, hover and Enter/Space activation. Focus is kept while a button is loading (D5). Text field `textInputAction` defaults are given per preset. |
| Targets and contrast | `MaterialTapTargetSize.padded`. Default colours come from M3 `ColorScheme` pairs, verified by the `textContrastGuideline` test. Custom colours are the consumer's responsibility (documented). |
| Text scale and narrow widths | Labels wrap, and there are no fixed heights (only `minHeight`). Tests run at 320 dp width with `TextScaler.linear(2.0)`. |

---

## 8. Test plan

### 8.1 Unit tests (`test/theme`, `test/config`, `test/button/*_style_test`, `test/text_field/*_style_test`)
- `copyWith`, `merge` (null semantics, later wins), `lerp` (endpoints, midpoint, null handling), and `==`/`hashCode` for both style types and the theme.
- Resolution order: one test per layer, each proving it beats the layer below (AC-01.2).
- JSON: a valid full document, a round trip, every value kind (valid and boundary), and every error class (unknown key, wrong type, NaN/∞, out of range, bad colour, bad enum, bad variant name, too many variants, unsupported version, non-object root). The exception path is asserted exactly.
- `SsoValidators`: each validator and `compose` ordering.
- The numeric formatter: typing, pasting, sign and decimal rules.

### 8.2 Widget tests
| Area | Cases (AC refs) |
|---|---|
| Button rendering | Each variant renders the right Material widget, in light and dark, with colours from `ColorScheme` (AC-01.1). Size tokens are applied. Widget style overrides one property only (AC-01.2). |
| Button disabled | `onPressed: null`: tap, Enter and Space do nothing; semantics report disabled (AC-01.3). |
| Button async | `Completer`-driven: loading shown, second tap ignored, reset on success and error, `onError` receives the error and stack, `FlutterError.reportError` is used when there is no handler (`tester.takeException`), unmounted mid-flight is safe, controlled `isLoading` blocks the press (AC-02.1–02.4). Synchronous throw path. Size is unchanged while loading. |
| Button a11y | Tab focus with a visible indicator, Enter/Space activation, focus kept during loading, icon label announced, loading label in semantics (AC-03.1–03.3). |
| Custom variants | Applied over the base variant. An unknown name asserts in debug (AC-09.1–09.2). |
| Text field Form | `validate()` false shows the error, `forceErrorText` wins, `onSaved` (AC-04.1). |
| Presets | Keyboard type, action and autofill per preset (AC-04.2). Numeric "12a3" becomes "123" (AC-04.3). Consumer formatter order (AC-04.4). |
| Password and clear | Toggle visibility and label. Clear empties the field, fires `onChanged('')` and keeps focus. Clear is hidden when read-only or disabled (AC-05.1–05.3). |
| Ownership | External controller and node remain usable after dispose. Each of the four `didUpdateWidget` swap cases preserves text and selection (AC-06.1–06.3). Leak tracking (§10). |
| Debounce | `fakeAsync`/`tester.pump(duration)`: one callback with the final value, nothing after dispose, cancelled on configuration change (AC-07.1–07.2). |
| Theme runtime | Swapping `themeMode` and the extension updates mounted widgets without changing state identity. Local `Theme` override is scoped to its subtree (AC-08.1–08.2). |
| Reduced motion | `disableAnimations: true`: no animation frames scheduled after the state change (AC-11.1). |
| Layout stress | Every variant, size and preset at 320 dp width with text scale 2.0: no overflow exceptions (AC-11.2). |
| Guidelines | `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline` on the default light and dark gallery (AC-11.3). |

### 8.3 Golden tests
None for 0.0.1. They're flaky across operating systems and fonts (R7), and the behaviour tests above cover the acceptance criteria.

### 8.4 Commands and CI (Phase 4/5)
`dart format --output=none --set-exit-if-changed .` · `flutter analyze` · `flutter test`, plus an example smoke run on macOS and Chrome locally. CI matrix: Flutter **3.27.x (the floor)** and **stable** on ubuntu-latest, plus `flutter build` of the example for web and linux.

---

## 9. Changes to approved Phase 1 acceptance criteria
| AC | Was | Proposed | Why |
|---|---|---|---|
| AC-03.2 | Missing icon label → debug assertion | `semanticLabel` is a **required** parameter of `SsoButton.icon` | A compile-time guarantee is stronger than a debug-only assert. |
| AC-03.3 | Loading → semantics report "non-interactive" | Loading → activation is ignored, **focus is kept**, and semantics announce `loadingSemanticLabel` | D5: a disabled Material button drops focus. |
| FR-T-06 | Clear action opt-in | `showClearButton` defaults on for `search` only | A reasonable preset default that can be overridden. |

## 10. Decisions requested at this gate
1. **Approve the design**, including the D1–D8 decisions and the AC changes in §9.
2. **Dev dependency:** may I add `leak_tracker_flutter_testing`, version-matched to the Flutter SDK's pin, as a **dev-only** dependency to verify AC-06.2 automatically? Without it, AC-06.2 is checked through disposal assertions only.
3. **Floor verification:** may I run `fvm install 3.27.4` (about 1 GB download into `~/fvm`) to verify the 3.27 floor locally in Phase 4? Otherwise the floor is verified only in CI.
4. **Sprint 0b at the start of Phase 3** (proposed): update `pubspec.yaml` (`sdk: ^3.6.0`, `flutter: ">=3.27.0"`, a real description, topics), enable the `public_member_api_docs` lint, remove the template `Calculator` and its test, and scaffold `example/` with `flutter create`.
5. **Still open for later:** Q1 (the meaning of "SSO") and Q12 (licence, repository URL) are needed before Phase 5.

---

## 11. Approval record and as-built changes

**2026-12-19: design approved by the package owner** ("approve"), including §9 and all four requests in §10.

During Phase 3 the implementation differed from this design in the following ways. Each change is covered by tests.

| Ref | Design said | As built | Why |
|---|---|---|---|
| D6 | 3.27 floor; `Color.toARGB32()` is available | Floor kept at 3.27. `toARGB32` **does not exist in 3.27**, so colours are encoded from the `.a/.r/.g/.b` accessors, which exist in 3.27 and are not deprecated later. | Found by running analyze on Flutter 3.27.4. |
| §2 | Enums in `sso_button.dart` | `SsoButtonSize` and `SsoButtonVariant` are in `button/sso_button_types.dart`. Public names are unchanged. | The theme no longer imports a widget file, which keeps the layering clean. |
| §2 | JSON parsing in the style files and `config/` | Style parsing lives next to each style class. Shared reading and encoding is in `config/json_reader.dart`, and lerp helpers are in `config/lerp.dart`. | Keeps each schema next to its type. |
| §4.2 | Loading label appended through the indicator's semantics | Loading is exposed as the button's semantic **value** ("Save", value "Loading"). The indicator itself is excluded from semantics. | The indicator fades in from opacity 0, so its label wasn't announced at first (found by a test). |
| §5.3 | The widget creates an internal `TextEditingController` | **No internal controller.** Without a `controller`, `TextFormField` owns one, and clearing goes through `FormFieldState.didChange`. Only an internal `FocusNode` is owned. | `TextFormField.reset()` behaves differently in 3.27 and 3.47 when a controller is passed in. Without one, `Form.reset()` restores `initialValue` the same way on both versions. Ownership guarantees are unchanged. |
| §5.4 | Clear button rebuilds through `ValueListenableBuilder` | The state tracks whether the field is empty and rebuilds only when that changes, listening to an external controller when there is one. | The suffix is removed when it isn't needed, instead of reserving space. |
| §8 | `flutter_lints ^6.0.0` (template) | Dev constraint `>=5.0.0 <7.0.0` | `flutter_lints` 6 requires Dart 3.8, so the package didn't resolve on the 3.27 floor. |
| §8 | Leak tracking verifies AC-06.2 | Leak tracking is enabled for all tests. The internal focus node's disposal is also asserted directly: using it after unmount or replacement throws. | A probe showed leak tracking only reports undisposed objects that are still reachable. |
| §8 | Tests use `containsSemantics` | Kept, with a documented `ignore`. | It's deprecated after 3.40, but its replacement `isSemantics` doesn't exist on 3.27. |

### 11.1 Rename (Phase 5)

**2026-12-19: before the first publish, the package owner renamed the package** from `sso_widget_components` to `tapform_widget_components`. This resolves Q1: the package no longer uses the "SSO" name.

- **Public names:** every `Sso` prefix becomes `Tapform`, for example `SsoButton` → `TapformButton` and `SsoComponentsTheme` → `TapformComponentsTheme`.
- **Imports:** the library moves to `package:tapform_widget_components/tapform_widget_components.dart`.
- **File names:** each `sso_*.dart` becomes `tapform_*.dart`.
- **Example app:** its identifiers change to `tapform_widget_components_example` and `dev.tapformwidgetcomponents`.

Behaviour is unchanged. The phase records above, and the earlier ones in `doc/`, keep the old names as they were written.
