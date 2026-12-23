# Development prompt — Tapform Widget Components

Act as a senior Flutter package engineer and follow SDLC with explicit approval gates.

Project: `tapform_widget_components`
Version: `0.0.1`
Local path: `/Users/tt-mobile.01/TT-Projects/Research/own_packages/tapform_widget_components`
Distribution: pub.dev and GitHub (`https://github.com/MrVannet/tapform_widget_components`). Pushing a `v<version>` tag on main creates the GitHub release and publishes to pub.dev through automated publishing (owner decision, 2026-12-23; it replaces the GitHub-only decision of 2026-12-22). Publishing still needs the owner's approval each time.

Read AGENTS.md and the relevant .github/skills/*/SKILL.md before changing code. Inspect the existing repository, Flutter/Dart versions, Git status and conventions. Do not overwrite existing work. If the package does not exist, propose `flutter create --template=package tapform_widget_components` from its parent directory.

## Scope
Only Button and TextField components. The button family includes `TapformQuantityStepper` (approved 2026-12-21). The TextField family includes `TapformDateField`, `TapformTimeField`, `TapformDropdownField`, `TapformAutocompleteField`, `TapformFileField`, `TapformOtpField`, `TapformPinField`, `TapformTagsField` and `TapformQuantityField` (approved 2026-12-23). Supporting styles, themes, validation, animation and configuration are permitted; do not add other public widget families. Target zero third-party runtime dependencies and all six Flutter platforms. Treat the following as proposed requirements until approved.

## Proposed requirements
- Button: filled, outlined, text and icon variants; sizes; leading/trailing icons; loading, disabled, hover, focus and pressed states; synchronous and asynchronous actions with duplicate-submit prevention and error propagation.
- TextField: standard, email, password, search, numeric and multiline presets; controller/focus integration, validation, formatters, clear action, password visibility, optional debounce, helper/error text and read-only/disabled states.
- Dynamic styling: immutable typed styles with copyWith and merge, runtime theme updates, Material light/dark fallback, local overrides, optional validated JSON style configuration (no executable callbacks from JSON).
- Motion: subtle press/focus/state transitions; reduced-motion support; accessible labels, keyboard navigation, contrast and text scaling.
- Example: interactive gallery for both components, theme toggle, style controls and validation examples.

## Phases and gates
1. Requirements: produce BRD/SRS, user stories, acceptance criteria, assumptions, risks and open questions. Stop for approval.
2. Design: propose public API, folder tree, style resolution, lifecycle and test plan. Stop for approval.
3. Implementation: implement approved scope in small reviewable changes; run targeted tests. Stop for review.
4. QA: run formatting, analysis, tests and example smoke checks; report actual results and platform gaps. Stop for approval.
5. Release: prepare README, CHANGELOG, license (confirm choice), metadata and CI. Releases are Git tags on GitHub; stop before pushing or tagging. Never push, tag or publish without explicit approval.

## Acceptance criteria
- Runtime theme changes update existing controls; widget overrides win per property.
- Async buttons prevent concurrent submissions, reset loading after success/error and handle disposal safely.
- TextFields integrate with Form validation; external controllers/focus nodes are not disposed by the package; internal resources and debounce timers are disposed.
- Invalid JSON is handled predictably with documented errors; no arbitrary code execution.
- Keyboard, screen-reader labels and reduced motion are supported; no overflow in representative narrow layouts and large text.
- Public API documented, example runs, format/analyze/tests pass; report any unverified checks.

Start with phase 1 only. Return findings, proposed requirements and questions, then wait for approval.
