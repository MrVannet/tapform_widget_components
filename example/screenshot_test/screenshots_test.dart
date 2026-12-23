// Renders the gallery's screens for the pub.dev screenshots.
//
// This folder is outside `test/`, so `flutter test` and CI skip it.
// Regenerate the images with `example/screenshot_test/generate.sh`.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components_example/main.dart';
import 'package:tapform_widget_components_example/pages/section.dart';

/// Phone viewport: 390 × 844 logical pixels at 3x.
const _logicalSize = Size(390, 844);
const _pixelRatio = 3.0;

/// Monospace fonts tried for the code blocks, in order. SF Mono is left
/// out on purpose: its licence limits it to Apple-platform mock-ups.
const _monospaceFonts = [
  '/System/Library/Fonts/Supplemental/Andale Mono.ttf',
  '/System/Library/Fonts/Supplemental/Courier New.ttf',
  '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',
];

Future<void> _load(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Loads Roboto and the Material Icons from the Flutter SDK, and a
/// monospace font, so text renders instead of the test font's boxes.
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    throw StateError('FLUTTER_ROOT is not set; run through generate.sh.');
  }
  final dir = '$root/bin/cache/artifacts/material_fonts';
  await _load('Roboto', [
    for (final style in ['Regular', 'Medium', 'Bold', 'Light', 'Italic'])
      '$dir/Roboto-$style.ttf',
  ]);
  await _load('MaterialIcons', ['$dir/MaterialIcons-Regular.otf']);
  final mono = _monospaceFonts.where((path) => File(path).existsSync());
  if (mono.isEmpty) throw StateError('No monospace font found.');
  await _load('monospace', [mono.first]);
}

/// One screenshot: the tab to open, the section to scroll to (`null` keeps
/// the top of the page), the theme, and the output file name.
typedef _Shot = ({String tab, String? section, bool dark, String file});

const _shots = <_Shot>[
  (tab: 'Buttons', section: null, dark: false, file: '1_buttons'),
  (tab: 'Buttons', section: 'Pill', dark: false, file: '2_button_types'),
  (tab: 'Fields', section: 'Variants', dark: false, file: '3_text_fields'),
  (
    tab: 'Fields',
    section: 'Specialised fields',
    dark: false,
    file: '4_specialised_fields',
  ),
  (tab: 'Form', section: null, dark: false, file: '5_forms'),
  (tab: 'Styles', section: null, dark: false, file: '6_style_editor'),
  (tab: 'JSON', section: null, dark: false, file: '7_json_theme'),
  (tab: 'Fields', section: 'Variants', dark: true, file: '8_dark_mode'),
];

void main() {
  setUpAll(_loadFonts);

  for (final shot in _shots) {
    testWidgets(shot.file, (tester) async {
      tester.view.physicalSize = _logicalSize * _pixelRatio;
      tester.view.devicePixelRatio = _pixelRatio;
      addTearDown(tester.view.reset);

      // The app bar title scrolls after a 2 s pause. Everything before the
      // final settle uses zero-time pumps, so the capture happens inside
      // that pause and the title reads from its start.
      await tester.pumpWidget(const GalleryApp());
      if (shot.dark) {
        await tester.tap(find.byIcon(Icons.dark_mode));
        await tester.pump();
      }
      await tester.tap(find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(shot.tab),
      ));
      await tester.pump();

      if (shot.section case final title?) {
        final section = find.byWidgetPredicate(
          (widget) => widget is Section && widget.title == title,
        );
        // The page's vertical list, not a horizontal one inside it.
        final list = find
            .byWidgetPredicate((widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down)
            .first;
        await tester.scrollUntilVisible(
          section,
          400,
          scrollable: list,
          duration: Duration.zero,
        );
        await tester.ensureVisible(section);
        // Leave a little space between the app bar and the heading.
        final position = tester.state<ScrollableState>(list).position;
        position.jumpTo(position.pixels - 16);
        await tester.pump();
      }

      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(GalleryApp),
        matchesGoldenFile('out/${shot.file}.png'),
      );
    });
  }
}
