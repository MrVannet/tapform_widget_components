import 'package:flutter/painting.dart';

/// A font offered by the gallery: the family written in sample code, and
/// the families tried on each platform.
///
/// The example bundles no font files, so these use fonts installed on the
/// device and look slightly different per platform. In an app, bundle the
/// font in `pubspec.yaml` and use its family name.
class DemoFont {
  /// Creates a font choice.
  const DemoFont(this.family, this.fallback);

  /// The family name used in sample code; `null` for the theme's font.
  final String? family;

  /// Installed families tried when [family] is not available.
  final List<String> fallback;

  /// A text style that selects this font.
  TextStyle get textStyle => TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback.isEmpty ? null : fallback,
      );
}

/// The fonts offered by the gallery, by display name.
const demoFonts = <String, DemoFont>{
  'System': DemoFont(null, []),
  'Serif': DemoFont('serif', ['Georgia', 'Times New Roman', 'Noto Serif']),
  'Mono': DemoFont('monospace', ['Menlo', 'Consolas', 'Courier']),
};
