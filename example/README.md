# tapform_widget_components example

An interactive gallery for `TapformButton`, `TapformTextField` and `TapformComponentsTheme`.

```bash
cd example
flutter run
```

Tabs:

- **Buttons**: every variant, size and state; seed colour, radius, size and
  enabled controls; a custom `danger` variant; async actions that succeed,
  fail (handled by `onError`) or stay loading.
- **Fields**: every text field preset, debounced search, read-only,
  disabled, forced error and custom-styled fields.
- **Form**: a sign-up form with `TapformValidators`, password confirmation, a
  simulated server error and an async submit button.
- **JSON**: edit a theme as JSON, apply it at runtime and see strict parse
  errors with their JSON path.

Use the sun/moon toggle in the app bar to switch between light, system and
dark mode.
