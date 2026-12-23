---
name: dynamic-styling
description: Implement typed dynamic styles, theme resolution and safe JSON configuration.
---

# Dynamic Styling

Use immutable styles with copyWith, merge and equality; define null/reset semantics. Resolve each property from widget override, component theme, Material theme and package fallback. Support runtime changes and light/dark themes; implement ThemeExtension lerp if applicable. Resolve state colors consistently. For approved JSON support use explicit allowlists, bounded finite numeric values, validated colors/enums and documented parse errors; never execute callbacks or code from JSON. Test precedence, theme updates and invalid input.

## Completion
Report changes, evidence, unresolved issues and required approval. Stay within Button and TextField scope.
