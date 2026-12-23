import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';
import 'package:tapform_widget_components_example/main.dart';
import 'package:tapform_widget_components_example/pages/forms/demo_forms.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final (name, size) in [
    ('phone', const Size(1080, 2400)),
    ('desktop', const Size(4200, 2400)),
  ]) {
    testWidgets('every practical form renders on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp());
      await tester.tap(find.text('Form'));
      await settle(tester);
      for (final form in demoForms) {
        final chip = find.widgetWithText(ChoiceChip, form.title);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: form.title);
        expect(find.text(form.description), findsOneWidget);
      }
    });

    testWidgets('the fields page renders on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp());
      await tester.tap(find.text('Fields'));
      await settle(tester);
      final list = find.byType(Scrollable).first;
      for (final title in [
        'Variants',
        'Input types',
        'Specialised fields',
        'States',
        'Sizes',
      ]) {
        await tester.scrollUntilVisible(find.text(title), 300,
            scrollable: list);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: title);
      }
    });
  }

  testWidgets('the playground updates its preview and code', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('Fields'));
    await settle(tester);

    for (final variant in TapformTextFieldVariant.values) {
      final chip = find.widgetWithText(ChoiceChip, variant.name).first;
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: variant.name);
      expect(
        find.textContaining('TapformTextFieldVariant.${variant.name}'),
        findsWidgets,
      );
    }

    final chip = find.widgetWithText(ChoiceChip, 'creditCard');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await settle(tester);
    expect(
      find.textContaining('type: TapformTextFieldType.creditCard'),
      findsOneWidget,
    );
  });

  testWidgets('registration waits for the username check', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('Form'));
    await settle(tester);

    final username = find.widgetWithText(TapformTextField, 'Username');
    await tester.enterText(
      find.descendant(of: username, matching: find.byType(TextField)),
      'ada',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.text('This username is already taken'), findsOneWidget);
  });
}
