---
name: pubdev-release
description: Prepare version 0.0.1 for pub.dev with documentation and CI.
---

# Pubdev Release

Verify package name availability, actual SDK constraints, metadata, repository links and approved license. README must show install, import, API examples, themes and limitations. CHANGELOG must list only implemented features. Add GitHub Actions for format, analyze and tests with a supported Flutter version. Run dart pub publish --dry-run; inspect included files and exclude secrets. Report blockers and actual results. Never run dart pub publish, push or tag without explicit approval.

## Completion
Report changes, evidence, unresolved issues and required approval. Stay within Button and TextField scope.
