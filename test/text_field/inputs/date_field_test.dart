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
  final date = DateTime(2024, 3, 15);

  testWidgets('renders across variants in light and dark', (tester) async {
    for (final brightness in Brightness.values) {
      for (final variant in [
        TapformTextFieldVariant.outlined,
        TapformTextFieldVariant.filled,
        TapformTextFieldVariant.glass,
        TapformTextFieldVariant.neumorphic,
        TapformTextFieldVariant.gradient,
        TapformTextFieldVariant.minimal,
      ]) {
        await tester.pumpWidget(_form(
          TapformDateField(
            variant: variant,
            label: 'Date',
            initialValue: date,
          ),
          brightness: brightness,
        ));
        expect(tester.takeException(), isNull);
        expect(find.text('Mar 15, 2024'), findsOneWidget);
      }
    }
  });

  testWidgets('picks a date with the Material picker', (tester) async {
    DateTime? changed;
    await tester.pumpWidget(_form(TapformDateField(
      label: 'Date',
      initialPickerDate: date,
      onChanged: (value) => changed = value,
    )));
    await tester.tap(find.byType(TapformDateField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(changed, DateTime(2024, 3, 20));
    expect(find.text('Mar 20, 2024'), findsOneWidget);
  });

  testWidgets('cancelling the picker keeps the value', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_form(TapformDateField(
      initialValue: date,
      onChanged: (_) => calls++,
    )));
    await tester.tap(find.byTooltip('Choose date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text('Mar 15, 2024'), findsOneWidget);
  });

  testWidgets('Enter on the focused field opens the picker', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(_form(TapformDateField(
      focusNode: focusNode,
      initialValue: date,
    )));
    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('clear button removes the value', (tester) async {
    DateTime? changed = date;
    await tester.pumpWidget(_form(TapformDateField(
      initialValue: date,
      onChanged: (value) => changed = value,
    )));
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(changed, isNull);
    expect(find.byTooltip('Clear'), findsNothing);
  });

  testWidgets('validates, saves and resets in a Form', (tester) async {
    final formKey = GlobalKey<FormState>();
    DateTime? saved;
    final changes = <DateTime?>[];
    await tester.pumpWidget(_form(
      TapformDateField(
        label: 'Date',
        isRequired: true,
        initialValue: null,
        initialPickerDate: date,
        onChanged: changes.add,
        onSaved: (value) => saved = value,
      ),
      formKey: formKey,
    ));
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);

    await tester.tap(find.byTooltip('Choose date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, date);

    formKey.currentState!.reset();
    await tester.pump();
    expect(changes.last, isNull);
    expect(find.text('Mar 15, 2024'), findsNothing);
  });

  testWidgets('custom validator and range check', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(_form(
      TapformDateField(
        initialValue: DateTime(1800),
        validator: (value) => 'custom',
      ),
      formKey: formKey,
    ));
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Date is out of range'), findsOneWidget);
  });

  testWidgets('disabled field does not open the picker', (tester) async {
    await tester.pumpWidget(_form(TapformDateField(
      enabled: false,
      initialValue: date,
    )));
    await tester.tap(find.byType(TapformDateField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.byTooltip('Clear'), findsNothing);
  });

  group('manual input', () {
    testWidgets('parses typed text on submit', (tester) async {
      DateTime? changed;
      await tester.pumpWidget(_form(TapformDateField(
        allowManualInput: true,
        onChanged: (value) => changed = value,
      )));
      expect(find.text('mm/dd/yyyy'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '03/15/2024');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(changed, date);
      expect(find.text('03/15/2024'), findsOneWidget);
    });

    testWidgets('shows an error for invalid and out-of-range text',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(_form(
        TapformDateField(
          allowManualInput: true,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        formKey: formKey,
      ));
      await tester.enterText(find.byType(TextField), 'not a date');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Enter a valid date'), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);

      await tester.enterText(find.byType(TextField), '01/01/2040');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Date is out of range'), findsOneWidget);
    });

    testWidgets('commits on focus loss', (tester) async {
      DateTime? changed;
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_form(Column(
        children: [
          TapformDateField(
            allowManualInput: true,
            onChanged: (value) => changed = value,
          ),
          Focus(focusNode: other, child: const SizedBox(height: 10)),
        ],
      )));
      await tester.enterText(find.byType(TextField), '03/15/2024');
      other.requestFocus();
      await tester.pump();
      expect(changed, date);
    });
  });

  testWidgets('RTL and large text render at 320 px without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: TapformDateField(
              label: 'تاريخ الميلاد',
              initialValue: date,
              helperText: 'Pick a date',
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes button semantics with the value', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_form(TapformDateField(
      label: 'Birthday',
      initialValue: date,
    )));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Birthday')),
      // containsSemantics is deprecated on newer Flutter, but its
      // replacement does not exist on the 3.27 floor.
      // ignore: deprecated_member_use
      containsSemantics(
        label: 'Birthday',
        value: 'Mar 15, 2024',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
