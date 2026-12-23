// Regression tests for issues found in code review before 0.0.1.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/core/field_borders.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  group('phone', () {
    Future<List<TapformPhoneNumber?>> pumpPhone(
      WidgetTester tester, {
      TapformPhoneOptions options = const TapformPhoneOptions(
        initialCountry: TapformCountry.cambodia,
      ),
    }) async {
      final numbers = <TapformPhoneNumber?>[];
      await tester.pumpWidget(
        app(
          TapformTextField.phone(
            phoneOptions: options,
            onPhoneChanged: numbers.add,
          ),
        ),
      );
      return numbers;
    }

    testWidgets('a trunk 0 does not count towards the digit limit',
        (tester) async {
      final numbers = await pumpPhone(tester);
      await tester.enterText(find.byType(TextField), '0971234567');
      expect(fieldText(tester), '097 123 4567');
      expect(numbers.last!.nationalNumber, '971234567');
      expect(numbers.last!.e164, '+855971234567');
    });

    testWidgets('a pasted number with the dial code loses the code',
        (tester) async {
      final numbers = await pumpPhone(tester);
      await tester.enterText(find.byType(TextField), '+855 12 345 678');
      expect(fieldText(tester), '12 345 678');
      expect(numbers.last!.e164, '+85512345678');
    });

    testWidgets('formatAsYouType false keeps the digits ungrouped',
        (tester) async {
      await pumpPhone(
        tester,
        options: const TapformPhoneOptions(
          initialCountry: TapformCountry.cambodia,
          formatAsYouType: false,
        ),
      );
      await tester.enterText(find.byType(TextField), '12345678');
      expect(fieldText(tester), '12345678');
    });

    testWidgets('without a country the number is international',
        (tester) async {
      final numbers = await pumpPhone(
        tester,
        options: const TapformPhoneOptions(showCountrySelector: false),
      );
      await tester.enterText(find.byType(TextField), '+1 201 555 0123');
      expect(numbers.last!.country, isNull);
      expect(numbers.last!.e164, '+12015550123');
    });
  });

  group('percentage range', () {
    testWidgets('negative values inside the range are accepted',
        (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField.percentage(
            percentageOptions: TapformPercentageOptions(min: -200, max: 100),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '-150');
      expect(fieldText(tester), '-150');
      await tester.enterText(find.byType(TextField), '101');
      expect(fieldText(tester), isNot('101'));
      await tester.enterText(find.byType(TextField), '-201');
      expect(fieldText(tester), isNot('-201'));
    });
  });

  testWidgets('OTP completes again after the caller clears the controller',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final completed = <String>[];
    await tester.pumpWidget(
      app(TapformOtpField(controller: controller, onCompleted: completed.add)),
    );
    await tester.enterText(find.byType(EditableText), '111111');
    await tester.pump();
    controller.clear();
    await tester.pump();
    await tester.enterText(find.byType(EditableText), '222222');
    await tester.pump();
    expect(completed, ['111111', '222222']);
  });

  testWidgets('card masking works with a caller-owned controller',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(
        TapformTextField.creditCard(
          controller: controller,
          cardOptions: const TapformCardOptions(maskWhenUnfocused: true),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '4242424242424242');
    expect(controller.text, '4242 4242 4242 4242');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editable.buildTextSpan().toPlainText(), '•••• •••• •••• 4242');
    // Changes from code still reach the field.
    controller.text = '5555 5555 5555 4444';
    await tester.pump();
    expect(
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .buildTextSpan()
          .toPlainText(),
      '•••• •••• •••• 4444',
    );
  });

  testWidgets('a field shape beats a theme radius', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: const Scaffold(
          body: TapformTextField(shape: TapformTextFieldShape.extraRounded),
        ),
      ),
    );
    final border = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!
        .enabledBorder! as GlowOutlineInputBorder;
    expect(border.borderRadius, BorderRadius.circular(24));
  });

  testWidgets('a manual date with a custom formatter survives focus loss',
      (tester) async {
    final changes = <DateTime?>[];
    await tester.pumpWidget(
      app(
        TapformDateField(
          allowManualInput: true,
          initialValue: DateTime(2026, 12, 23),
          formatter: (d) => '${d.day} Dec ${d.year}',
          onChanged: changes.add,
        ),
      ),
    );
    expect(find.text('23 Dec 2026'), findsOneWidget);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(find.text('Enter a valid date'), findsNothing);
    expect(find.text('23 Dec 2026'), findsOneWidget);
  });

  testWidgets('restored text reaches form validation and save', (tester) async {
    final formKey = GlobalKey<FormState>();
    String? saved;
    await tester.pumpWidget(
      MaterialApp(
        restorationScopeId: 'app',
        home: Scaffold(
          body: Form(
            key: formKey,
            child: TapformTextField(
              restorationId: 'name',
              isRequired: true,
              onSaved: (v) => saved = v,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Alice');
    await tester.pump();
    await tester.restartAndRestore();
    expect(find.text('Alice'), findsOneWidget);
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, 'Alice');
  });

  testWidgets('sensitive fields are not restored', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        restorationScopeId: 'app',
        home: Scaffold(
          body: Column(
            children: [
              TapformTextField(
                type: TapformTextFieldType.password,
                restorationId: 'password',
              ),
              TapformTextField(
                type: TapformTextFieldType.creditCard,
                restorationId: 'card',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'secret');
    await tester.enterText(find.byType(TextField).last, '4242424242424242');
    await tester.pump();
    final data = await tester.getRestorationData();
    expect(data.toString(), isNot(contains('secret')));
    expect(data.toString(), isNot(contains('4242')));
    await tester.restartAndRestore();
    for (final field in find.byType(TextField).evaluate()) {
      expect((field.widget as TextField).controller!.text, isEmpty);
    }
  });

  group('labels above the field name the input', () {
    testWidgets('text field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester
          .pumpWidget(app(const TapformTextField.minimal(label: 'Email')));
      final node = tester.getSemantics(find.byType(EditableText));
      expect(node.label, contains('Email'));
      handle.dispose();
    });

    testWidgets('tags field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(const TapformTagsField<String>(label: 'Interests')),
      );
      expect(find.bySemanticsLabel(RegExp('Interests')), findsWidgets);
      handle.dispose();
    });
  });
}
