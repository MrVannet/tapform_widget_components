# sso_widget_components — Phase 1: Requirement Analysis

| Item | Value |
|---|---|
| Package | `sso_widget_components` 0.0.1 |
| Phase | 1 — Requirements (awaiting approval) |
| Date | 2026-12-19 |
| Toolchain inspected | Flutter 3.47.5 stable, Dart 3.13.4, macOS arm64 host |
| Sources | `AGENTS.md`, `DEVELOPMENT_PROMPT.md` (DP), kickoff prompt (KP), kit skills in `~/Downloads/sso_widget_components_agent_kit/.github/skills/` |

**Status legend.** **Confirmed** means the item is a hard constraint stated in AGENTS.md, DP or KP. **Proposed** means the item comes from DP's "proposed requirements" and stays proposed until you approve it. **Agent proposal** means I suggest it to fill a gap, and it needs your decision. Nothing marked Proposed or Agent proposal is binding until you approve this document.

---

## 0. Current-state findings

| # | Finding | Impact |
|---|---|---|
| F1 | The project is a fresh `flutter create --template=package` scaffold. `lib/` has only the template `Calculator` class, and `test/` has its single test. | Greenfield. The template code will be replaced in Phase 3. |
| F2 | **This is not a Git repository.** | No baseline, diff review or rollback. "Inspect Git status" cannot be satisfied. |
| F3 | **`.github/skills/` is missing from the project.** The kit ZIP in `~/Downloads` contains it, but only `AGENTS.md`, `DEVELOPMENT_PROMPT.md` and `INSTALL.md` were copied in. Those three files are byte-identical to the kit. I read the skills from the kit folder. | Future sessions and agents will not find the skills unless they are copied in. |
| F4 | `pubspec.yaml` has `sdk: ^3.13.4`, `flutter: ">=1.17.0"`, an empty `homepage` and a template description. | The constraints are inconsistent: Dart 3.13 implies a very recent Flutter. A minimum SDK of 3.13 excludes most current users. The metadata will fail pub.dev scoring. |
| F5 | `LICENSE` is "TODO", and the README and CHANGELOG are template text. | Blocks release (Phase 5). |
| F6 | Baseline checks, run 2026-12-19: `flutter pub get` OK; `flutter analyze` reported no issues; `flutter test` passed 1/1; `dart format --set-exit-if-changed` made 0 changes. | Clean starting point. |
| F7 | There is no `example/` app, CI or `.pubignore`. | To be created in later phases. |
| F8 | The pub.dev name availability has not been checked. | Must be checked before release. See Q12. |

---

## 1. Business Requirements Document (BRD)

### 1.1 Problem statement
Flutter teams rebuild the same Button and TextField wrappers in every app, with styling, loading states, async handling, validation and accessibility handled inconsistently. This package provides those two controls once, themed centrally and with predictable behaviour.

### 1.2 Business objectives
| ID | Objective | Status |
|---|---|---|
| BO-1 | Publish a lightweight, production-quality Flutter package on pub.dev at 0.0.1. | Confirmed |
| BO-2 | Provide reusable, dynamically styled Button and TextField components only. | Confirmed |
| BO-3 | Let consumers restyle the components centrally, with light/dark mode, without forking widget code. | Confirmed (KP) |
| BO-4 | Have no third-party runtime dependencies, to keep the footprint and supply-chain risk low. | Confirmed (DP "target") |
| BO-5 | Support all six Flutter platforms: Android, iOS, web, macOS, Windows and Linux. | Confirmed (DP "target") |

### 1.3 Stakeholders
| Stakeholder | Interest |
|---|---|
| Package owner (you) | Scope control, quality, approval at each gate, release decision |
| App developers (consumers) | Simple API, theming, predictable lifecycle, documentation |
| End users of consumer apps | Responsive, accessible, readable controls |
| Users of assistive technology | Screen-reader labels, keyboard navigation, reduced motion, text scaling |
| pub.dev / Flutter ecosystem | Metadata, documentation, platform support, pub points |

### 1.4 Scope
**In scope:** Button, TextField, and their supporting styles, theme, validation helpers, input formatting, animation, JSON style configuration, example app, tests, CI and release preparation.

**Out of scope (exclusions):**
- Any other widget family, such as dropdowns, checkboxes, dialogs or cards. This also covers a **Form** wrapper: the package integrates with Flutter's `Form` and does not replace it.
- Cupertino-specific or adaptive visuals. Material 3 is the base unless Q3 decides otherwise.
- Authentication or "SSO" logic of any kind. See Q1.
- Loading styles or JSON from network or files. The package only accepts an already-decoded `Map`.
- Executable behaviour from JSON, such as callbacks, expressions or validators.
- Haptics, sounds, localisation bundles and analytics. These are not requested.
- Publishing, tagging or pushing without explicit approval.

### 1.5 Success criteria
- Every acceptance criterion in §5 is demonstrated by an automated test or a documented manual check.
- `dart format`, `flutter analyze` and `flutter test` pass in CI. `dart pub publish --dry-run` reports no errors.
- The public API is fully documented in dartdoc. The example app runs on at least one platform locally, and CI verifies the rest where possible.

---

## 2. Software Requirements Specification (SRS)

### 2.1 Product perspective
This is a Flutter UI library built on Material widgets (`FilledButton`/`OutlinedButton`/`TextButton`/`IconButton`, `TextFormField`) and Flutter's `ThemeExtension` mechanism. It has no platform channels, so it is pure Dart and works on all six platforms.

### 2.2 Constraints
| ID | Constraint | Status |
|---|---|---|
| C-1 | Only Button and TextField public widget families. | Confirmed |
| C-2 | No third-party runtime dependencies. Dev dependencies are limited to `flutter_test` and `flutter_lints`, which are already present. | Confirmed (adding any requires approval) |
| C-3 | A single public barrel, `lib/sso_widget_components.dart`. Internals go in `lib/src/`. | Confirmed |
| C-4 | Styles are immutable and offer `copyWith`, `merge` and equality. | Confirmed (AGENTS/DP) |
| C-5 | JSON never executes code. Only allowlisted keys are accepted, values are validated, and errors are documented. | Confirmed |
| C-6 | Caller-owned controllers and focus nodes are never disposed by the package. | Confirmed (DP AC) |
| C-7 | Version 0.0.1, pre-1.0 semver. Breaking changes are allowed but must be recorded in the CHANGELOG. | Confirmed |

### 2.3 Assumptions (need your confirmation)
- A1: The visual baseline is Material 3, and default colours come from `Theme.of(context).colorScheme`. No external design spec or Figma file exists. If one does, please share it.
- A2: Consumers use `MaterialApp`, or at least provide a `Theme` and `MaterialLocalizations`.
- A3: "Custom component variants" means consumers can define and name extra styles, such as "danger" or "success", beyond the built-in variants. See Q5.
- A4: "Responsive layouts" means the controls adapt to their constraints: full width or intrinsic width, no overflow at narrow widths or with large text. It does **not** mean a breakpoint or grid system. See Q6.
- A5: "Input formatting" means first-class support for Flutter `TextInputFormatter`s, plus sensible defaults per preset. It does **not** mean a library of masks for phone numbers, cards or dates. See Q7.

---

## 3. Functional requirements

### 3.1 Button (FR-B)
| ID | Requirement | Status |
|---|---|---|
| FR-B-01 | Variants: `filled`, `outlined`, `text`, `icon` (icon-only). | Proposed (DP) |
| FR-B-02 | Sizes: `small`, `medium`, `large`, each with height, padding, font and icon-size tokens. | Proposed (DP) |
| FR-B-03 | Optional leading and trailing icons, alongside a text label or custom child. | Proposed (DP) |
| FR-B-04 | A `null` `onPressed` disables the button, matching Material semantics. | Proposed (skill) |
| FR-B-05 | `onPressed` accepts a sync or async callback (`FutureOr<void> Function()?`). While a returned `Future` is pending, the button shows a loading state. | Proposed (DP) |
| FR-B-06 | Duplicate-submit prevention: taps, key presses and semantic actions are ignored while an async action is in flight. | Proposed (DP) |
| FR-B-07 | Loading resets after both success and failure (`try/finally`). No `setState` is called after unmount. | Proposed (DP) |
| FR-B-08 | Error propagation: an async error goes to `onError(error, stackTrace)` if provided. Otherwise it is reported via `FlutterError.reportError` and never silently swallowed. See Q8. | Agent proposal |
| FR-B-09 | Controlled loading: an explicit `isLoading` overrides internal state and also blocks presses. | Proposed (skill) |
| FR-B-10 | Visual states: enabled, hovered, focused, pressed, disabled, loading. Each one is styleable. | Proposed (DP) |
| FR-B-11 | Width: intrinsic by default, with an `expand` (full-width) option. | Agent proposal (A4) |
| FR-B-12 | The loading indicator keeps the button's size stable, with no layout jump. | Agent proposal |

### 3.2 TextField (FR-T)
| ID | Requirement | Status |
|---|---|---|
| FR-T-01 | Presets: `standard`, `email`, `password`, `search`, `numeric`, `multiline`. Each sets the keyboard type, text input action, autofill hints, obscuring, line count and default formatters. | Proposed (DP) |
| FR-T-02 | Built on `TextFormField`, so it takes part in `Form` validate, save and reset. | Proposed (skill) |
| FR-T-03 | Optional external `TextEditingController` and `FocusNode`. When none is given, the widget creates and disposes its own. Swapping them in `didUpdateWidget` is handled correctly. | Proposed (DP) |
| FR-T-04 | `validator` and `autovalidateMode` pass through. An external `errorText` overrides the validator's message. | Proposed (DP) |
| FR-T-05 | Formatters: consumer `inputFormatters` are appended after the preset defaults. Numeric uses digits-only. See Q7 on decimals and negatives. | Proposed (DP) |
| FR-T-06 | An optional clear action, shown only when the field is enabled, editable and non-empty. | Proposed (DP) |
| FR-T-07 | The password preset has a visibility toggle with an accessible label that reflects its state. | Proposed (DP) |
| FR-T-08 | Optional debounce: `onDebouncedChanged` fires once after `debounceDuration` of inactivity. The timer is cancelled on dispose and when the configuration changes. | Proposed (DP) |
| FR-T-09 | Label, hint, helper text, error text, prefix and suffix are supported. | Proposed (DP) |
| FR-T-10 | Read-only and disabled states are styled distinctly and exposed to semantics. | Proposed (DP) |
| FR-T-11 | Input values are never logged, and the password field is excluded from autocorrect and suggestions. | Proposed (skill) |
| FR-T-12 | Optional reusable validators, such as `required`, `email`, `minLength`, `maxLength`, `pattern` and `compose`. They are pure functions, and messages are passed in by the caller. See Q9. | Agent proposal |

### 3.3 Styling and theming (FR-S)
| ID | Requirement | Status |
|---|---|---|
| FR-S-01 | Immutable `ButtonStyle` and `TextFieldStyle` types (prefix to be decided in Q2), each with `copyWith`, `merge`, `==`/`hashCode` and `lerp`. | Proposed (DP) |
| FR-S-02 | A central theme delivered as a `ThemeExtension` on `ThemeData`, so `MaterialApp.theme`/`darkTheme` and runtime theme changes work natively. | Proposed (skill) |
| FR-S-03 | Each property is resolved in this order: **widget override → component theme (variant entry) → Material `ThemeData`/`ColorScheme` → package fallback**. The first non-null value wins. | Proposed (DP/skill) |
| FR-S-04 | Light and dark mode work with no theme extension configured, using `ColorScheme`-derived defaults. | Proposed (DP) |
| FR-S-05 | Changing the theme at runtime updates already-mounted controls, with an animated transition between themes. | Proposed (DP AC) |
| FR-S-06 | Custom named variants: the theme can register extra styles by name, and a widget selects one by name. See Q5. | Agent proposal (A3) |
| FR-S-07 | Local overrides: a subtree can be re-themed using Flutter's `Theme` and `copyWith`. No extra provider widget is needed. | Agent proposal |

### 3.4 JSON style configuration (FR-J)
| ID | Requirement | Status |
|---|---|---|
| FR-J-01 | `fromJson(Map<String, Object?>)` and `toJson()` for the theme and both style types. A round trip preserves values. | Proposed (DP) |
| FR-J-02 | Allowlisted keys only. The handling of unknown keys depends on Q10. | Confirmed (C-5) |
| FR-J-03 | Colours accept `#RGB`, `#RRGGBB` and `#AARRGGBB`. Numbers must be finite and bounded, for example radius 0–1000 and font size 1–200. Enums are matched by exact name. | Proposed (skill) |
| FR-J-04 | Invalid input raises a documented typed exception that carries a JSON path and reason (for example `button.variants.danger.backgroundColor: invalid colour "#GG0000"`). The input is never partially applied silently. | Agent proposal (see Q10) |
| FR-J-05 | JSON can never supply callbacks, widgets, icons by code point, fonts from network, or validators. | Confirmed (C-5) |

### 3.5 Motion and accessibility (FR-M)
| ID | Requirement | Status |
|---|---|---|
| FR-M-01 | Subtle implicit animations for press, hover, focus, state, loading and error changes, with durations set by theme tokens. | Proposed (DP) |
| FR-M-02 | When `MediaQuery.disableAnimations` is true, animations are reduced to zero duration. No feedback relies on motion alone. | Proposed (DP) |
| FR-M-03 | Semantics: button role, enabled state, and a label that is required for icon-only buttons. Loading is announced, for example "Loading". Text fields expose label, error and obscured states. | Proposed (DP) |
| FR-M-04 | Keyboard: Tab/Shift+Tab focus traversal, Enter/Space to activate buttons, a visible focus indicator, and text field submit on the input action. | Proposed (DP) |
| FR-M-05 | Minimum touch target of 48×48 dp by default, following Material's `materialTapTargetSize`. | Proposed (skill) |
| FR-M-06 | No overflow at 320 dp width with a text scale of 2.0. | Proposed (DP AC) |
| FR-M-07 | Default colour pairs meet WCAG 2.2 AA contrast. Consumer-supplied colours are the consumer's responsibility and will be documented as such. | Agent proposal |
| FR-M-08 | Built-in semantic strings ("Show password", "Clear text", "Loading") can be overridden through parameters, with English defaults. See Q11. | Agent proposal |

### 3.6 Example application (FR-E)
| ID | Requirement | Status |
|---|---|---|
| FR-E-01 | An `example/` gallery of every button variant, size and state, and every text field preset. | Proposed (DP) |
| FR-E-02 | A light/dark/system toggle and live style controls (colour, radius, size). | Proposed (DP) |
| FR-E-03 | Async demo buttons, one that succeeds and one that fails. | Agent proposal |
| FR-E-04 | A form demo with validation, formatters and debounce. | Proposed (DP) |
| FR-E-05 | A JSON style demo that applies a sample theme and shows parse errors. | Agent proposal |

### 3.7 Delivery (FR-D)
| ID | Requirement | Status |
|---|---|---|
| FR-D-01 | Unit and widget tests covering §5. Golden tests only where they are deterministic. | Proposed (skill) |
| FR-D-02 | GitHub Actions: format, analyze and test on a pinned stable Flutter, plus a publish dry run. | Confirmed (KP) |
| FR-D-03 | README with install, import, examples, theming, JSON and limitations, plus a CHANGELOG that lists only implemented features. | Confirmed (KP/skill) |

---

## 4. Non-functional requirements
| ID | Category | Requirement |
|---|---|---|
| NFR-01 | Dependencies | Zero third-party runtime dependencies. Only the Flutter SDK. |
| NFR-02 | Platforms | Pure Dart, compatible with Android, iOS, web, macOS, Windows and Linux. Local verification is limited to what this Mac can run. See R6. |
| NFR-03 | SDK range | The lowest Flutter/Dart version that supports the APIs used (`WidgetStateProperty`, `ThemeExtension`, M3), not the current `^3.13.4`. See Q4. |
| NFR-04 | Performance | No unnecessary rebuilds: styles are resolved once per build, constructors are `const` where possible, there is no per-frame allocation in idle state, and animation controllers exist only where implicit animations can't do the job. |
| NFR-05 | Memory and lifecycle | Every owned controller, focus node, timer and animation controller is disposed. Async completion after unmount is safe. |
| NFR-06 | Accessibility | Meets FR-M-01 to FR-M-08. Verified with Flutter's `meetsGuideline` matchers for tap target, labelled tap target and text contrast. |
| NFR-07 | Security | JSON is data-only, with bounded values and no code execution. Input values are never logged. No secrets in the repository. |
| NFR-08 | Documentation | 100% of the public API has dartdoc, enforced with the `public_member_api_docs` lint. Ownership and callback semantics are documented. |
| NFR-09 | Code quality | `flutter_lints` with no analyzer issues. `dart format` is clean. Templates and TODOs are removed. |
| NFR-10 | Testability | The public API can be tested without platform channels. Tests are deterministic, with fake async for debounce and async buttons. |
| NFR-11 | pub.dev quality | Aim for the maximum pub points: complete metadata, example, documentation, platform support and an OSI licence. |
| NFR-12 | API stability | A small public API, with internals in `lib/src` and not exported. Every exported symbol is a deliberate decision. |

---

## 5. User stories and acceptance criteria (Given/When/Then)

**US-01 — Consistent buttons.** As an app developer, I want themed button variants and sizes so that every screen looks consistent.
- AC-01.1: Given no theme extension, when I render each variant in light and dark mode, then the colours come from the active `ColorScheme` and none is hard-coded.
- AC-01.2: Given a theme style for `filled` and a widget-level `style` that sets only `backgroundColor`, when rendered, then the background comes from the widget and every other property from the theme.
- AC-01.3: Given `onPressed: null`, when the user taps the button or presses Enter or Space on it, then nothing fires and semantics report it as disabled.

**US-02 — Safe async actions.** As an app developer, I want buttons that run async work safely so that users can't double-submit.
- AC-02.1: Given an `onPressed` that returns a `Future`, when it is tapped, then the button shows loading and ignores further activations until the `Future` completes.
- AC-02.2: Given the `Future` throws, when it completes, then loading resets, `onError` receives the error and stack trace, and no exception is lost.
- AC-02.3: Given the button is removed from the tree mid-action, when the `Future` later completes, then no `setState` is called and no error is thrown.
- AC-02.4: Given `isLoading: true` is passed in, when the button is tapped, then `onPressed` is not called and the loading state is shown.

**US-03 — Accessible buttons.** As a keyboard or screen-reader user, I want to reach and operate buttons and understand their state.
- AC-03.1: Given focus traversal, when I press Tab, then the button receives focus, shows a visible indicator, and Enter or Space activates it.
- AC-03.2: Given an icon-only button, when it is constructed without a semantic label, then a debug assertion fails. When a label is given, the label is announced.
- AC-03.3: Given loading, then semantics expose a loading label and report the button as non-interactive.

**US-04 — Text input with validation.** As an app developer, I want text field presets that work inside `Form` so that I write less boilerplate.
- AC-04.1: Given a field inside a `Form` with a validator, when `formKey.currentState!.validate()` runs on invalid input, then it returns false and the error text is shown and announced.
- AC-04.2: Given the `email` preset, when focused, then the email keyboard and autofill hints are applied.
- AC-04.3: Given the `numeric` preset, when the user types or pastes "12a3", then the field contains "123".
- AC-04.4: Given consumer formatters, then they run after the preset defaults.

**US-05 — Password and clear.** As an end user, I want to reveal my password and clear a field easily.
- AC-05.1: Given the `password` preset, then text is obscured, and toggling changes both the visibility and the toggle's semantic label.
- AC-05.2: Given a non-empty enabled field with clear enabled, when clear is activated, then the text is emptied, `onChanged("")` fires, and focus stays in the field.
- AC-05.3: Given a read-only or disabled field, then the clear action is not shown.

**US-06 — Resource ownership.** As an app developer, I want the widget never to dispose resources I own.
- AC-06.1: Given an external controller and focus node, when the widget is disposed, then both remain usable.
- AC-06.2: Given no external controller, when the widget is disposed, then its internal controller and focus node are disposed. Leak tracking reports no leaks.
- AC-06.3: Given an internal controller is replaced by an external one in `didUpdateWidget`, then the internal one is disposed and the text is preserved as specified in the Phase 2 design.

**US-07 — Debounced search.** As an app developer, I want debounced change callbacks so that search does not fire on every keystroke.
- AC-07.1: Given `debounceDuration` of 300 ms, when the user types three characters within 300 ms, then `onDebouncedChanged` fires once, with the final value.
- AC-07.2: Given a pending debounce, when the widget is disposed, then the callback never fires and no timer remains.

**US-08 — Central theming and dark mode.** As an app developer, I want to define styles once and switch light/dark at runtime.
- AC-08.1: Given separate light and dark extensions, when the app's `themeMode` changes, then mounted controls update without being recreated.
- AC-08.2: Given a `Theme` override wrapping a subtree, then only that subtree uses the override.

**US-09 — Custom variants.** As an app developer, I want to define a named variant such as "danger" once and reuse it. *(Depends on Q5.)*
- AC-09.1: Given a theme with variant "danger", when a button requests "danger", then that style is applied over the base variant.
- AC-09.2: Given an unknown variant name, then a debug assertion fails, and release builds fall back to the base style.

**US-10 — Safe JSON styles.** As an app developer, I want to load styles from remote config JSON safely.
- AC-10.1: Given valid JSON, when parsed, then the resulting theme equals the equivalent Dart-constructed theme, and `toJson` round-trips.
- AC-10.2: Given an invalid colour, an out-of-range number, a wrong type or a non-finite number, when parsed, then a typed exception reports the JSON path and reason, and nothing is applied.
- AC-10.3: Given keys that look like code (for example `"onPressed"`), then they are never executed and are treated as unknown keys.

**US-11 — Motion and inclusivity.** As a user who has reduced motion turned on, I want no non-essential animation.
- AC-11.1: Given `disableAnimations: true`, then state transitions complete without animation frames.
- AC-11.2: Given 320 dp width and text scale 2.0, when every variant, size and preset is rendered, then no overflow errors occur.
- AC-11.3: Given default themes, then the Flutter accessibility guideline tests pass for tap target size, labelled tap targets and text contrast.

**US-12 — Evaluation via example.** As a prospective user, I want an interactive example so that I can judge the package quickly.
- AC-12.1: Given `example/`, when it is run on a supported device, then all components, a theme toggle, style controls, async success and failure, form validation and a JSON demo are reachable.

**US-13 — Release readiness.** As the package owner, I want CI and a clean dry run before any publish decision.
- AC-13.1: Given a pull request, then CI runs the format check, analyze and tests, and fails on any issue.
- AC-13.2: Given release preparation, then `dart pub publish --dry-run` reports no errors and the included file list has been reviewed. Nothing is published without approval.

---

## 6. Risks and dependencies

### 6.1 Risks
| ID | Risk | Likelihood / Impact | Mitigation |
|---|---|---|---|
| R1 | No Git repository, so there is no history, diff review or rollback, and agents cannot preserve your changes reliably. | High / High | Run `git init` and make a baseline commit before Phase 3, with your approval (Q13). |
| R2 | The skills are missing from the repository, so other agents or sessions will skip them. | High / Medium | Copy the kit's `.github/skills/` into the project, with your approval (Q13). |
| R3 | The SDK floor `^3.13.4` excludes most consumers and lowers adoption. `flutter: ">=1.17.0"` is inaccurate. | High / Medium | Choose and verify a realistic minimum in Phase 2 (Q4), and test it in a CI matrix. |
| R4 | Scope creep from "custom variants", "responsive" and "input formatting", which are open-ended. | Medium / High | The definitions in A3–A5 and Q5–Q7 must be approved before design. |
| R5 | Async edge cases: errors swallowed, `setState` after dispose, a race between controlled and internal loading. | Medium / High | Explicit state-machine tests (AC-02.x). |
| R6 | Platform verification gap: the local host can test macOS and web, and iOS and Android only with a simulator or emulator. Windows and Linux can't be verified locally. | High / Medium | Widget tests are platform-neutral. CI matrix builds of `example/` on Linux and Windows runners. Gaps are reported honestly. |
| R7 | Golden tests are flaky across operating systems and font rendering. | Medium / Low | Use goldens sparingly, generated on one pinned CI OS, or skip them for 0.0.1. |
| R8 | JSON contract lock-in: once published, key names become public API. | Medium / Medium | Add a `version` field to the JSON schema, keep the allowlist minimal, and document it. |
| R9 | Name and branding: "SSO" usually means Single Sign-On, which may mislead pub.dev users, and name availability is unverified. | Medium / Medium | Q1, Q12. |
| R10 | Flutter has announced plans to move Material and Cupertino into separate packages. Depending on the timeline, imports or the SDK floor may need to change. | Low–Medium / Medium | Check the current status in Phase 2 and isolate Material imports. |
| R11 | Contrast cannot be guaranteed for consumer-supplied colours. | Medium / Low | Document it. Defaults are verified (FR-M-07). |

### 6.2 Dependencies
- **Runtime:** Flutter SDK only (`flutter/material.dart`, `flutter/services.dart`, `flutter/semantics.dart`).
- **Dev:** `flutter_test` and `flutter_lints` ^6.0.0, both already present. `leak_tracker_flutter_testing` ships with the SDK test tooling, and I'd confirm before using it.
- **External/process:** a GitHub repository URL for `homepage`/`repository` and CI; a licence decision; a pub.dev account and verified publisher (your decision); a decision on the name check.
- **Decisions:** Q1–Q13 below.

---

## 7. Preliminary public API (to be finalised in Phase 2)

> This sketch is here so the requirements can be reviewed concretely. The `Sso` prefix is a placeholder until Q2 is answered. Phase 2 will finalise names, nullability, the folder tree, resolution internals and the test plan.

```dart
// lib/sso_widget_components.dart — the single barrel
export 'src/button/sso_button.dart';          // SsoButton, SsoButtonVariant, SsoButtonSize
export 'src/button/sso_button_style.dart';    // SsoButtonStyle
export 'src/text_field/sso_text_field.dart';  // SsoTextField, SsoTextFieldType
export 'src/text_field/sso_text_field_style.dart';
export 'src/text_field/sso_validators.dart';  // only if Q9 = yes
export 'src/theme/sso_components_theme.dart'; // SsoComponentsTheme (ThemeExtension)
export 'src/config/sso_style_exception.dart'; // SsoStyleFormatException
```

```dart
enum SsoButtonVariant { filled, outlined, text, icon }
enum SsoButtonSize { small, medium, large }

class SsoButton extends StatefulWidget {
  const SsoButton({
    super.key,
    required this.onPressed,          // FutureOr<void> Function()? — null => disabled
    this.label,                       // String? (or `child`)
    this.child,
    this.variant = SsoButtonVariant.filled,
    this.customVariant,               // String? — named theme variant (Q5)
    this.size = SsoButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading,                   // bool? — non-null => controlled loading
    this.onError,                     // void Function(Object, StackTrace)?
    this.expand = false,              // full width
    this.style,                       // SsoButtonStyle? — per-property override
    this.semanticLabel,
    this.focusNode, this.autofocus = false,
  });

  const SsoButton.icon({ required Widget icon, required String semanticLabel, ... });
}

enum SsoTextFieldType { standard, email, password, search, numeric, multiline }

class SsoTextField extends StatefulWidget {
  const SsoTextField({
    super.key,
    this.type = SsoTextFieldType.standard,
    this.controller,                  // caller-owned, never disposed by package
    this.focusNode,                   // caller-owned, never disposed by package
    this.initialValue,
    this.label, this.hint, this.helperText, this.errorText,
    this.validator, this.autovalidateMode,
    this.inputFormatters,             // appended after preset defaults
    this.onChanged, this.onSubmitted, this.onSaved,
    this.onDebouncedChanged, this.debounceDuration,
    this.showClearButton = false,
    this.enabled = true, this.readOnly = false,
    this.prefixIcon, this.suffixIcon,
    this.maxLength, this.minLines, this.maxLines,
    this.textInputAction, this.autofillHints,
    this.style,                       // SsoTextFieldStyle?
    this.clearButtonSemanticLabel, this.showPasswordSemanticLabel, this.hidePasswordSemanticLabel,
  });
}

@immutable
class SsoComponentsTheme extends ThemeExtension<SsoComponentsTheme> {
  const SsoComponentsTheme({
    this.button,                      // SsoButtonStyle? base
    this.buttonVariants = const {},   // Map<SsoButtonVariant, SsoButtonStyle>
    this.customButtonVariants = const {}, // Map<String, SsoButtonStyle> (Q5)
    this.textField,                   // SsoTextFieldStyle?
    this.animationDuration, this.animationCurve,
  });
  static SsoComponentsTheme of(BuildContext context); // resolved, never null
  factory SsoComponentsTheme.fromJson(Map<String, Object?> json); // throws SsoStyleFormatException
  Map<String, Object?> toJson();
  // copyWith, lerp, ==, hashCode
}
```

Style types will contain nullable visual properties only: colours per state, border, radius, padding, minimum size, text style subset, elevation and icon size. Each has `copyWith`, `merge(other)` (other's non-null values win), `lerp`, `fromJson` and `toJson`.

---

## 8. Development roadmap (Agile, gated)

| Phase / Sprint | Content | Exit gate |
|---|---|---|
| **P1 Requirements** (this document) | BRD/SRS, stories, AC, risks, open questions | **Your approval of this document and answers to Q1–Q13** |
| Sprint 0 — Setup *(after approval)* | `git init` and baseline commit, copy skills, fix pubspec metadata and SDK floor, replace the template | Reviewed diff |
| **P2 Design** | Final API, folder tree, style-resolution algorithm, async-button state machine, text field lifecycle, JSON schema v1, test plan | **Design approval** |
| P3 Sprint 1 — Foundation | Theme extension, style types (copyWith/merge/lerp/==), resolution and unit tests | Review |
| P3 Sprint 2 — Button | Variants, sizes, states, async/controlled loading, errors, semantics, motion and widget tests | Review |
| P3 Sprint 3 — TextField | Presets, Form integration, ownership, formatters, clear, password toggle, debounce, validators and tests | Review |
| P3 Sprint 4 — JSON + Example | Parser and serializer with error paths and tests, example gallery app | **Implementation review** |
| **P4 QA** | Format, analyze, tests, accessibility guideline tests, narrow and large-text checks, example smoke run on available targets, gap report | **QA approval** |
| **P5 Release prep** | README, CHANGELOG, licence, metadata, `.pubignore`, GitHub Actions, `dart pub publish --dry-run` | **Explicit publish approval. I will not publish, push or tag without it.** |

---

## 9. Open questions (decisions needed before Phase 2)

| # | Question | My recommendation |
|---|---|---|
| Q1 | What does "SSO" stand for? Is it a brand or organisation, or Single Sign-On? Should the pub.dev description mention it? | If it's a brand, keep it and explain it in the README. If it's unrelated to Single Sign-On, consider the naming risk (R9). |
| Q2 | What public class prefix should the components use, such as `SsoButton`/`SsoTextField`, or something else? | `Sso` prefix, which avoids clashes with Material's `TextField` and `ButtonStyle`. |
| Q3 | Material 3 only, or also Cupertino/adaptive visuals? | Material 3 only for 0.0.1. |
| Q4 | Minimum supported Flutter/Dart version? | The lowest version that supports the needed APIs, to be verified in Phase 2. I'd target roughly Flutter 3.27+ rather than 3.47. |
| Q5 | Custom variants: are named custom variants in the theme, as in A3/FR-S-06, required for 0.0.1? | Yes, as a `Map<String, Style>` in the theme. It's small and JSON-friendly. |
| Q6 | Responsive: is "adapts to constraints plus full-width option, no overflow" (A4) enough? | Yes. No breakpoint system. |
| Q7 | Formatting: are the built-in preset formatters (digits-only for numeric) plus consumer formatters enough? Should numeric allow decimals or negatives? | Yes, with an optional `allowDecimal`/`allowNegative` on numeric. No masks. |
| Q8 | Async error handling: should errors go to `onError`, falling back to `FlutterError.reportError`? | Yes. Errors are never swallowed or rethrown into zones. |
| Q9 | Should the package ship a small validators helper (FR-T-12), with caller-supplied messages? | Yes, minimal: `required`, `email`, `minLength`, `maxLength`, `pattern`, `compose`. |
| Q10 | JSON strictness: should unknown keys **throw** (strict) or be **ignored with a debug warning**? Should there be a lenient `tryFromJson`? | Strict by default, so typos are caught. No partial application. Skip `tryFromJson` for 0.0.1. |
| Q11 | Localisation of built-in accessibility strings? | Overridable parameters with English defaults. No l10n bundle. |
| Q12 | May I check pub.dev for name availability later? It sends the package name to pub.dev. Which licence (MIT / BSD-3-Clause / Apache-2.0)? What is the repository URL? | Name check in Phase 5. BSD-3-Clause (the Flutter ecosystem norm) or MIT. |
| Q13 | May I run `git init` with a baseline commit, and copy the kit's `.github/skills/` into the project as Sprint 0? | Yes, before any code changes. |

---

---

## 10. Approval record

**2026-12-19: Phase 1 approved by the package owner** with the reply "approve". No individual answers were given, so the recommendations in §9 are adopted as the decisions below.

| # | Decision |
|---|---|
| Q1 | **Open.** The meaning of "SSO" was not given. It is treated as a brand name. The package makes no Single Sign-On claims. To be revisited before release (R9). |
| Q2 | `Sso` class prefix. |
| Q3 | Material 3 only for 0.0.1. |
| Q4 | The lowest Flutter version that supports the needed APIs, determined in Phase 2. |
| Q5 | Named custom variants in the theme (`Map<String, SsoButtonStyle>`). |
| Q6 | Constraint-adaptive layout plus a full-width option. No breakpoint system. |
| Q7 | Preset formatters plus consumer formatters. The numeric preset gets `allowDecimal`/`allowNegative`. No masks. |
| Q8 | `onError` callback, falling back to `FlutterError.reportError`. |
| Q9 | Minimal validators helper: `required`, `email`, `minLength`, `maxLength`, `pattern`, `compose`. |
| Q10 | Strict JSON: unknown keys throw. No partial application. No `tryFromJson` in 0.0.1. |
| Q11 | Overridable semantic-label parameters with English defaults. |
| Q12 | Name check deferred to Phase 5. **Licence and repository URL are still open** and must be decided before Phase 5. |
| Q13 | Done: `git init` and baseline commit `cf73a72`; the kit's `.github/skills/` copied into the project. |

*End of Phase 1.*
