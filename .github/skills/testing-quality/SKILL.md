---
name: testing-quality
description: Verify package behavior with automated tests and honest reporting.
---

# Testing Quality

Add unit tests for style merging and JSON; widget tests for button states, async failures, text input validation, controller ownership, debounce, theme changes and accessibility. Add deterministic golden tests where useful. Run dart format --output=none --set-exit-if-changed ., flutter analyze, flutter test. Run example smoke tests on available targets; report unavailable platforms. Do not weaken assertions or suppress errors to pass CI.

## Completion
Report changes, evidence, unresolved issues and required approval. Stay within Button and TextField scope.
