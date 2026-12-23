import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';
import 'package:tapform_widget_components_example/main.dart';
import 'package:tapform_widget_components_example/pages/buttons_page.dart';
import 'package:tapform_widget_components_example/pages/marquee_text.dart';

/// The gallery has an always-loading demo button whose spinner never
/// settles, so advance time in fixed steps instead of pumpAndSettle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('every gallery tab renders without errors', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    expect(find.byType(TapformButton), findsWidgets);

    for (final label in ['Styles', 'Fields', 'Form', 'JSON', 'Buttons']) {
      await tester.tap(find.text(label));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  for (final (name, size) in [
    ('phone', const Size(1080, 2400)),
    ('desktop', const Size(4200, 2400)),
  ]) {
    testWidgets('every playground type renders on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp());
      for (final kind in ButtonKind.values) {
        final chip = find.widgetWithText(ChoiceChip, kind.label);
        await tester.ensureVisible(chip);
        await tester.pump();
        await tester.tap(chip);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: kind.label);
        expect(
            find.textContaining(kind == ButtonKind.stepper
                ? 'TapformQuantityStepper('
                : 'TapformButton.${kind.name}('),
            findsOneWidget);
      }
    });
  }

  testWidgets('the playground font changes the button and its code',
      (tester) async {
    // Wide layout: controls, preview and code sit side by side.
    tester.view.physicalSize = const Size(4200, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    Future<void> pick(String label) async {
      final chip = find.widgetWithText(ChoiceChip, label);
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await settle(tester);
    }

    await pick('Serif');
    // The playground preview comes before the showcase.
    final button = find.widgetWithText(TapformButton, 'Continue').first;
    final material = tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );
    expect(material.textStyle!.fontFamily, 'serif');
    expect(
      find.textContaining("style: TapformButtonStyle(textStyle: "
          "TextStyle(fontFamily: 'serif')),"),
      findsOneWidget,
    );

    // With a colour accent both go into one style.
    await pick('Coral');
    expect(
        find.textContaining('  style: TapformButtonStyle(\n'
            '    backgroundColor: Color(0xFFC62828),\n'
            "    textStyle: TextStyle(fontFamily: 'serif'),\n"
            '  ),'),
        findsOneWidget);

    // The stepper shows the font on its value.
    await pick('Stepper');
    expect(
        find.textContaining("valueTextStyle: TextStyle(fontFamily: 'serif')"),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the code sample can be copied', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.bySemanticsLabel('Copy code'));
    await settle(tester);
    expect(copied.single, startsWith('TapformButton.primary('));
    expect(find.text('Code copied'), findsOneWidget);
  });

  testWidgets('dark mode toggle switches the theme', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.byTooltip('Dark'));
    await settle(tester);
    final context = tester.element(find.byType(TapformButton).first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('the form shows validation errors', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('Form'));
    await settle(tester);
    await tester.ensureVisible(find.text('Create account'));
    await tester.pump();
    await tester.tap(find.text('Create account'));
    await settle(tester);
    expect(find.text('Enter your name'), findsOneWidget);
  });

  testWidgets('invalid JSON shows the error path', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('JSON'));
    await settle(tester);
    await tester.ensureVisible(find.text('Try an invalid colour'));
    await tester.pump();
    await tester.tap(find.text('Try an invalid colour'));
    await settle(tester);
    expect(
      find.textContaining(r'$.button.customVariants.danger.backgroundColor'),
      findsOneWidget,
    );
  });

  testWidgets('the style editor restyles the button and its code',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('Styles'));
    await settle(tester);

    final chip = find.widgetWithText(ChoiceChip, 'Coral');
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await settle(tester);
    final mono = find.widgetWithText(ChoiceChip, 'Mono');
    await tester.ensureVisible(mono);
    await tester.pump();
    await tester.tap(mono);
    await settle(tester);

    final button = find.widgetWithText(TapformButton, 'Save changes');
    final material = tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );
    expect(material.color, const Color(0xFFE64A19));
    expect(material.textStyle!.fontFamily, 'monospace');
    expect(find.textContaining('backgroundColor: Color(0xFFE64A19)'),
        findsOneWidget);
    expect(find.textContaining("fontFamily: 'monospace'"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the style editor sets text colour and shape', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('Styles'));
    await settle(tester);

    Future<void> pick(String label) async {
      final chip = find.widgetWithText(ChoiceChip, label);
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await settle(tester);
    }

    await pick('Yellow');
    await pick('Stadium');
    final button = find.widgetWithText(TapformButton, 'Save changes');
    final material = tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );
    expect(material.textStyle!.color, const Color(0xFFFFD54F));
    expect(material.shape, isA<StadiumBorder>());
    expect(find.textContaining('foregroundColor: Color(0xFFFFD54F)'),
        findsOneWidget);
    expect(find.textContaining('shape: TapformButtonShape.stadium'),
        findsOneWidget);
    expect(find.textContaining('borderRadius:'), findsNothing);
    // Stadium has no corner radius, so the slider is off.
    final radius = find.descendant(
      of: find.ancestor(
        of: find.text('Corner radius'),
        matching: find.byType(Row),
      ),
      matching: find.byType(Slider),
    );
    expect(tester.widget<Slider>(radius).onChanged, isNull);
    expect(find.textContaining('Low contrast'), findsNothing);

    // Yellow text on the light "Sun" background is hard to read.
    await pick('Sun');
    expect(find.textContaining('Low contrast'), findsOneWidget);
  });

  testWidgets('the plan sample changes the button colour', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('Styles'));
    await settle(tester);

    final business = find.text('Business');
    await tester.scrollUntilVisible(business, 300,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(business);
    await tester.pump();
    await tester.tap(business);
    await settle(tester);
    expect(find.text('Upgrade to Business'), findsOneWidget);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.widgetWithText(TapformButton, 'Upgrade to Business'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, const Color(0xFFEF6C00));
  });

  group('app bar title', () {
    Finder moving() => find.descendant(
          of: find.byType(MarqueeText),
          matching: find.byType(Transform),
        );

    testWidgets('scrolls when it does not fit', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp());
      await tester.pump();
      // Two copies follow each other so the loop is seamless.
      expect(
        find.descendant(
          of: find.byType(MarqueeText),
          matching: find.text(appTitle),
        ),
        findsNWidgets(2),
      );
      final start =
          tester.widget<Transform>(moving()).transform.getTranslation();
      // Past the two-second rest at the start of the loop.
      await tester.pump(const Duration(seconds: 3));
      final later =
          tester.widget<Transform>(moving()).transform.getTranslation();
      expect(later.x, lessThan(start.x));
      expect(find.bySemanticsLabel(appTitle), findsOneWidget);
    });

    testWidgets('stays still when it fits', (tester) async {
      tester.view.physicalSize = const Size(4200, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp());
      await tester.pump();
      expect(find.text(appTitle), findsOneWidget);
      expect(moving(), findsNothing);
    });

    testWidgets('stays still with reduced motion', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: GalleryApp(),
        ),
      );
      await tester.pump();
      final title = tester.widget<Text>(find.text(appTitle));
      expect(title.overflow, TextOverflow.ellipsis);
      expect(moving(), findsNothing);
    });
  });
}
