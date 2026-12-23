# Agent instructions

Project: tapform_widget_components, version 0.0.1. Scope: Button (including the quantity stepper) and TextField only. The TextField family includes the specialised field widgets approved 2026-12-23: date, time, dropdown, autocomplete, file, OTP, PIN, tags and quantity fields.

Read DEVELOPMENT_PROMPT.md. Use relevant skills under .github/skills; do not assume the agent auto-discovers them. Preserve user changes, inspect Git status, avoid destructive commands and never commit secrets. Ask before adding dependencies, changing public APIs after approval, expanding scope or publishing. Follow existing repository conventions. Use component-first architecture and a single public barrel export; keep internals under lib/src. Prefer native Flutter APIs and immutable styles. Document public APIs and ownership semantics. Do not claim tests ran unless executed. Report changed files, commands/results, risks and next approval gate. Do not push, tag or publish without authorization.

## Skill routing
- requirement-analysis: requirements and acceptance criteria
- package-architecture: public API and structure
- button-development: button behavior
- textfield-development: input behavior
- dynamic-styling: theme and JSON styles
- motion-accessibility: animations and inclusive UI
- testing-quality: verification
- pubdev-release: documentation and CI (pub.dev gets version 0.0.1 only, published manually by the owner; CI never publishes; the package is also available from GitHub)
