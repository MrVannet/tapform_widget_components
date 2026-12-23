import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../../helpers/app.dart';

Widget _form(
  Widget child, {
  GlobalKey<FormState>? formKey,
  Brightness brightness = Brightness.light,
}) =>
    app(
      Padding(
        padding: const EdgeInsets.all(16),
        child: Form(key: formKey, child: child),
      ),
      brightness: brightness,
    );

void main() {
  const time = TimeOfDay(hour: 14, minute: 30);

  testWidgets('renders across variants in light and dark', (tester) async {
    for (final brightness in Brightness.values) {
      for (final variant in [
        TapformTextFieldVariant.outlined,
        TapformTextFieldVariant.filled,
        TapformTextFieldVariant.glass,
        TapformTextFieldVariant.neumorphic,
        TapformTextFieldVariant.pill,
      ]) {
        await tester.pumpWidget(_form(
          TapformTimeField(variant: variant, label: 'Time', initialValue: time),
          brightness: brightness,
        ));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('shows 12- and 24-hour formats', (tester) async {
    await tester.pumpWidget(_form(const TapformTimeField(
      initialValue: time,
      use24HourFormat: false,
    )));
    expect(find.text('2:30 PM'), findsOneWidget);
    await tester.pumpWidget(_form(const TapformTimeField(
      initialValue: time,
      use24HourFormat: true,
    )));
    expect(find.text('14:30'), findsOneWidget);
  });

  testWidgets('follows the platform 24-hour setting by default',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(alwaysUse24HourFormat: true),
        child: Scaffold(body: TapformTimeField(initialValue: time)),
      ),
    ));
    expect(find.text('14:30'), findsOneWidget);
  });

  testWidgets('picks a time with the Material picker', (tester) async {
    TimeOfDay? changed;
    await tester.pumpWidget(_form(TapformTimeField(
      initialPickerTime: time,
      onChanged: (value) => changed = value,
    )));
    await tester.tap(find.byTooltip('Choose time'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(changed, time);
    expect(find.text('2:30 PM'), findsOneWidget);
  });

  testWidgets('the picker uses the 24-hour format of the field',
      (tester) async {
    await tester.pumpWidget(_form(const TapformTimeField(
      initialPickerTime: time,
      use24HourFormat: true,
    )));
    await tester.tap(find.byType(TapformTimeField));
    await tester.pumpAndSettle();
    expect(find.text('PM'), findsNothing);
    expect(find.text('14'), findsWidgets);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('Space on the focused field opens the picker', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(_form(TapformTimeField(
      focusNode: focusNode,
      initialValue: time,
    )));
    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('validates, saves, clears and resets in a Form', (tester) async {
    final formKey = GlobalKey<FormState>();
    TimeOfDay? saved;
    final changes = <TimeOfDay?>[];
    await tester.pumpWidget(_form(
      TapformTimeField(
        isRequired: true,
        initialValue: time,
        onChanged: changes.add,
        onSaved: (value) => saved = value,
        validator: (value) =>
            value != null && value.hour < 8 ? 'Too early' : null,
      ),
      formKey: formKey,
    ));
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, time);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(changes.last, isNull);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);

    formKey.currentState!.reset();
    await tester.pump();
    expect(changes.last, time);
    expect(find.text('2:30 PM'), findsOneWidget);
    expect(find.text('This field is required'), findsNothing);
  });

  testWidgets('disabled field does not open the picker', (tester) async {
    await tester.pumpWidget(_form(const TapformTimeField(
      enabled: false,
      initialValue: time,
    )));
    await tester.tap(find.byType(TapformTimeField));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('RTL and large text render at 320 px without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: TapformTimeField(
              label: 'ម៉ោងទទួល',
              initialValue: time,
              variant: TapformTextFieldVariant.filled,
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
