#!/usr/bin/env bash
# Regenerates the pub.dev screenshots in /screenshots.
#
# Renders the gallery's screens to PNG (screenshots_test.dart), then
# converts them to WebP with cwebp (`brew install webp`).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
example="$(dirname "$here")"
out="$(dirname "$example")/screenshots"

export FLUTTER_ROOT="${FLUTTER_ROOT:-$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")}"

cd "$example"
flutter test screenshot_test/screenshots_test.dart --update-goldens

mkdir -p "$out"
for png in "$here"/out/*.png; do
  name="$(basename "$png" .png)"
  cwebp -quiet -q 85 "$png" -o "$out/$name.webp"
done
rm -rf "$here/out"
ls -l "$out"
