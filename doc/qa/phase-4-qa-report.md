# sso_widget_components — Phase 4: QA report

| Item | Value |
|---|---|
| Phase | 4 — QA (awaiting approval) |
| Date | 2026-12-19 |
| Code under test | `bd957d1` plus the QA test additions committed with this report |
| Toolchains | Flutter 3.47.5 / Dart 3.13.4 (current), Flutter 3.27.4 / Dart 3.6.2 (oldest supported, via fvm) |
| Host | macOS 27.2.1, arm64, Xcode 27.2, Android SDK 36, Chrome |

Every result below comes from commands actually run on 2026-12-19. Nothing is extrapolated.

---

## 1. Automated checks

| Check | 3.47.5 | 3.27.4 |
|---|---|---|
| `dart format --output=none --set-exit-if-changed .` | 33 files, 0 changed | — |
| `flutter analyze` (package, with `public_member_api_docs`, strict casts and raw types) | No issues | No issues |
| `flutter test` (package, leak tracking on) | **109 passed**, 0 failed | **109 passed**, 0 failed |
| `flutter analyze` (example) | No issues | No issues |
| `flutter test` (example smoke tests) | 4 passed | 4 passed |
| `flutter test --coverage`, line coverage of `lib/` | **95.5 %** (887/929) | — |
| `dart doc` | 0 warnings, 0 errors | — |

The package has **zero runtime dependencies** besides the Flutter SDK. The dev dependencies are `flutter_test`, `flutter_lints` and `leak_tracker_flutter_testing`.

### Tests added during QA
- `test/button/button_style_adapter_test.dart`: hover, focus and press overlay opacities; no overlay or splash and a progress cursor while loading; border colour, width and disabled colour; fallback to the scheme's outline colour; elevation for enabled states only. The adapter's line coverage went from 68.9 % (31/45) to 100 % (45/45).
- The full `SsoTextFieldStyle.lerp`, and JSON string-length and non-string-key errors.
- **AC-08.2**: a local `Theme` override affects only its subtree. This criterion had no test before QA.

### Remaining uncovered lines (42)
These are defensive or diagnostic paths: `toString`, `UnsupportedError` for a font weight like 450 that schema v1 can't encode, `copyWith` branches already covered through `merge`, and one `identical` shortcut in the numeric formatter. None of them is a user-visible behaviour that lacks a test.

---

## 2. Example app smoke runs (the app was launched and used)

| Target | How | What was done | Result |
|---|---|---|---|
| **Web (Chrome, headless)** | `flutter build web`, served locally, driven over the Chrome DevTools Protocol by a dependency-free script | All 4 tabs; async success (spinner inside the button, size unchanged) and failure (`onError` snackbar); light/system/dark toggle; applying a JSON theme (whole app restyled); invalid colour (exact JSON path shown, previous theme kept); typing into form fields; validation messages; password reveal; debounced search (updates only after the quiet period) with clear button; numeric filtering (`12a3` became `123`, `-1.2.3x` became `-1.23`) | **Pass.** No console errors or exceptions. The only browser message was Chrome's verbose DOM hint about password forms. |
| **macOS desktop** | `flutter build macos --debug`, app launched, inspected through its Dart VM service | Launched; screenshots taken with the widget inspector; brightness switched dark and light through `ext.flutter.brightnessOverride` | **Pass.** It rendered correctly and the log had no errors. A "Pressed" snackbar shows a button was clicked in the real window (not by the QA script). `screencapture` was unavailable because the terminal has no Screen Recording permission. |
| **iOS Simulator** (iPhone 17, iOS 27.0) | `flutter build ios --simulator --debug`, then `simctl` install and launch | Launched; screenshot; system appearance switched to dark while running | **Pass.** It rendered correctly and followed the system dark mode live. The only log line was iOS's state-restoration warning. The simulator was shut down afterwards. `simctl` can't tap, so no taps were made on iOS. |
| **Android** | `flutter build apk --debug` | Compiled only | **Build passes. Not run:** no emulator (AVD) and no connected device. |
| **Windows** | — | — | **Not verified:** it can't be built on macOS. |
| **Linux** | — | — | **Not verified:** it can't be built on macOS. |

Screenshots are in [screenshots/](screenshots/).

---

## 3. Traceability: acceptance criteria to evidence

| AC | Evidence |
|---|---|
| AC-01.1 colours from `ColorScheme`, light and dark | `sso_button_test`: *colours come from the ColorScheme* (both brightnesses); web, macOS and iOS screenshots |
| AC-01.2 widget override replaces one property | *a widget override replaces one property only*; *each layer overrides the one below* |
| AC-01.3 disabled ignores input, reports disabled | *null onPressed ignores taps and reports disabled* |
| AC-02.1 loading and duplicate prevention | *shows loading, ignores repeat presses, resets on success*; web run |
| AC-02.2 error reaches `onError` and loading resets | *async errors go to onError*, *synchronous throws go to onError*, *errors are reported to FlutterError without onError*; web run (snackbar) |
| AC-02.3 removal mid-action is safe | *removal mid-action is safe and still reports errors* |
| AC-02.4 controlled `isLoading` | *controlled isLoading: true blocks presses*, *…false still blocks a second press* |
| AC-03.1 keyboard | *Tab focuses, Enter and Space activate* |
| AC-03.2 (revised) icon label required | Enforced at compile time (`required semanticLabel`); *icon-only buttons expose their semantic label* |
| AC-03.3 (revised) loading keeps focus and is announced | *focus is kept while loading*; *loading is announced with the label* |
| AC-04.1 `Form` validation | *validate() fails and shows the validator message*; web run |
| AC-04.2 email preset | *email preset* |
| AC-04.3 numeric filtering | *numeric preset filters input*; formatter unit tests; web run |
| AC-04.4 consumer formatter order | *consumer formatters run after preset formatters* |
| AC-05.1 password toggle | *password toggle changes visibility and label*; web run |
| AC-05.2 clear | *clear empties the field, notifies and keeps focus*; *clear also clears an external controller* |
| AC-05.3 clear hidden when read-only or disabled | *clear is hidden when read-only / disabled* |
| AC-06.1 external resources kept | *external controller and focus node survive disposal* |
| AC-06.2 internal resources disposed | *internal focus node is disposed with the widget / when replaced*; leak tracking on all tests |
| AC-06.3 swaps keep text | *swapping controllers keeps text*; *swapping focus nodes is safe* |
| AC-07.1 and 07.2 debounce | *fires once with the final value*; *cancelled on disposal / when the duration changes*; web run |
| AC-08.1 runtime theme change | *runtime theme changes update a mounted button* (state kept); web toggle; macOS `brightnessOverride`; iOS live appearance switch |
| AC-08.2 local override scoped | *a local Theme override applies to its subtree only* (added in QA) |
| AC-09.1 and 09.2 custom variants | *each layer overrides…* (`brand`); *an unknown custom variant fails an assertion* |
| AC-10.1 JSON equals Dart and round-trips | `json_test`: *equals the equivalent Dart theme and round-trips* |
| AC-10.2 invalid input gives path and nothing applied | `json_test` error groups; web run (previous theme kept) |
| AC-10.3 code-like keys | *unknown keys, including code-like keys, are rejected* |
| AC-11.1 reduced motion | *button state changes complete without animation frames* (duration zero); *password toggle swaps icons instantly* |
| AC-11.2 320 dp at 2× text | *no overflow at 320dp width with 2x text*; *buttons in a Row lay out without errors* |
| AC-11.3 Flutter accessibility guidelines | *meets Flutter accessibility guidelines* (tap target Android and iOS, labelled tap target, text contrast; light and dark) |
| AC-12.1 example reachable | example smoke tests (4) plus web, macOS and iOS runs |
| AC-13.1 and 13.2 CI and dry run | **Phase 5** |

---

## 4. Findings

| ID | Severity | Finding | Recommendation |
|---|---|---|---|
| QA-1 | Low (usability) | Long error and helper messages are **cut to one line** with an ellipsis. Material's default is a single line, and `SsoTextField` doesn't expose `errorMaxLines` or `helperMaxLines`. Seen with the JSON error path on web. | Add optional `errorMaxLines` and `helperMaxLines` parameters. This adds public API, so it **needs your approval**. |
| QA-2 | Info | The loading state of a `text`-variant button shows only a spinner, because the label fades out and the variant has no background. This matches the design. | No change, unless you prefer a different look. |
| QA-3 | Info | Leak tracking only reports undisposed objects that are still reachable, so the internal focus node's disposal is also asserted directly. | Already mitigated. |
| QA-4 | Info | Tests use `containsSemantics`, which is deprecated after 3.40, because its replacement doesn't exist on 3.27. | Switch when the floor reaches 3.40 or later. |

No defects were found in the package's behaviour during the smoke runs.

## 5. Gaps (not verified)
- **Android runtime, Windows and Linux** have not been run (§2). Proposed for Phase 5: a GitHub Actions matrix that builds the example for linux and windows on their runners, plus tests on 3.27.x and stable.
- **Real screen readers** (VoiceOver, TalkBack, NVDA) were not used. The evidence is semantics-tree assertions and Flutter's guideline checks.
- **Physical devices** were not tested. The connected iPads aren't in Developer Mode for wireless use.
- **Taps on macOS and iOS** weren't driven by QA tooling (permission and tooling limits). Taps were driven on web.
- **pub.dev scoring (`pana`)** was not run. It needs a global tool install, proposed for Phase 5.
