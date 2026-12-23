import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/core/field_borders.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

TextField textFieldOf(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

EditableText editableOf(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

InputBorder borderOf(WidgetTester tester) =>
    textFieldOf(tester).decoration!.enabledBorder!;

void main() {
  group('Form integration', () {
    testWidgets('validate() fails and shows the validator message',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: TapformTextField(
              label: 'Name',
              validator: TapformValidators.required('Name is required'),
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Name is required'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Ada');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Name is required'), findsNothing);
    });

    testWidgets('isRequired marks the label and validates', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: const TapformTextField(
              label: 'Email',
              isRequired: true,
              requiredMessage: 'Email is required',
            ),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText(includeSemanticsLabels: false) == 'Email *',
        ),
        findsOneWidget,
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      // Whitespace does not satisfy a required field.
      await tester.enterText(find.byType(TextField), '   ');
      expect(formKey.currentState!.validate(), isFalse);
    });

    testWidgets('errorText overrides the validator', (tester) async {
      await tester.pumpWidget(
        app(TapformTextField(errorText: 'Taken', validator: (_) => null)),
      );
      expect(find.text('Taken'), findsOneWidget);
    });

    testWidgets('errorText can be set and cleared after the first build',
        (tester) async {
      await tester.pumpWidget(app(const TapformTextField()));
      expect(find.text('Server error'), findsNothing);
      await tester
          .pumpWidget(app(const TapformTextField(errorText: 'Server error')));
      await tester.pumpAndSettle();
      expect(find.text('Server error'), findsOneWidget);
      await tester.pumpWidget(app(const TapformTextField()));
      await tester.pumpAndSettle();
      expect(find.text('Server error'), findsNothing);
    });

    testWidgets('save calls onSaved and reset restores initialValue',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      String? saved;
      final changes = <String>[];
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: TapformTextField(
              initialValue: 'start',
              onSaved: (v) => saved = v,
              onChanged: changes.add,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'edited');
      formKey.currentState!.save();
      expect(saved, 'edited');

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('start'), findsOneWidget);
      expect(changes.last, 'start');
    });

    testWidgets('reset with an external controller restores its text',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController(text: 'first');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: TapformTextField(controller: controller),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'second');
      formKey.currentState!.reset();
      await tester.pump();
      expect(controller.text, 'first');
    });

    testWidgets('validateOnFocusLost validates when focus leaves',
        (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        app(
          Column(
            children: [
              TapformTextField(
                validateOnFocusLost: true,
                validator: TapformValidators.minLength(3, 'Too short'),
              ),
              Focus(focusNode: other, child: const SizedBox(height: 10)),
            ],
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump();
      expect(find.text('Too short'), findsNothing);
      other.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Too short'), findsOneWidget);
    });

    testWidgets('validateOnChange validates while typing', (tester) async {
      await tester.pumpWidget(
        app(
          TapformTextField(
            validateOnChange: true,
            validator: TapformValidators.minLength(3, 'Too short'),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pumpAndSettle();
      expect(find.text('Too short'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pumpAndSettle();
      expect(find.text('Too short'), findsNothing);
    });

    testWidgets('onValidationChanged reports changes once', (tester) async {
      final formKey = GlobalKey<FormState>();
      final reports = <String?>[];
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: TapformTextField(
              isRequired: true,
              onValidationChanged: reports.add,
            ),
          ),
        ),
      );
      formKey.currentState!.validate();
      await tester.pump();
      formKey.currentState!.validate();
      await tester.pump();
      expect(reports, ['This field is required']);
      await tester.enterText(find.byType(TextField), 'x');
      formKey.currentState!.validate();
      await tester.pump();
      expect(reports, ['This field is required', null]);
    });
  });

  group('asynchronous validation', () {
    testWidgets('runs after the debounce and shows the result', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        app(
          TapformTextField(
            validateOnChange: true,
            asyncValidator: (value) async {
              calls.add(value);
              return value == 'taken' ? 'Already taken' : null;
            },
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'tak');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'taken');
      await tester.pump(const Duration(milliseconds: 399));
      expect(calls, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(calls, ['taken']);
      expect(find.text('Already taken'), findsOneWidget);
    });

    testWidgets('a stale result never replaces a newer one', (tester) async {
      final pending = <String, Completer<String?>>{};
      await tester.pumpWidget(
        app(
          TapformTextField(
            validateOnChange: true,
            validationDebounce: Duration.zero,
            asyncValidator: (value) =>
                (pending[value] = Completer<String?>()).future,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'first');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'second');
      await tester.pump();
      expect(pending.keys, ['first', 'second']);

      pending['second']!.complete(null);
      await tester.pumpAndSettle();
      pending['first']!.complete('First is invalid');
      await tester.pumpAndSettle();
      expect(find.text('First is invalid'), findsNothing);
    });

    testWidgets('exceptions show the failure text and are not rethrown',
        (tester) async {
      final key = GlobalKey<TapformTextFieldState>();
      await tester.pumpWidget(
        app(
          TapformTextField(
            key: key,
            initialValue: 'x',
            asyncValidator: (_) async => throw StateError('network'),
          ),
        ),
      );
      final result = key.currentState!.validateAsync();
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(find.text('Could not validate. Try again.'), findsOneWidget);
    });

    testWidgets('shows progress while validating', (tester) async {
      final completer = Completer<String?>();
      final key = GlobalKey<TapformTextFieldState>();
      await tester.pumpWidget(
        app(
          TapformTextField(
            key: key,
            initialValue: 'x',
            asyncValidator: (_) => completer.future,
          ),
        ),
      );
      final result = key.currentState!.validateAsync();
      await tester.pump();
      expect(key.currentState!.isValidating, isTrue);
      completer.complete(null);
      await tester.pumpAndSettle();
      expect(key.currentState!.isValidating, isFalse);
      expect(await result, isTrue);
    });

    testWidgets('the async validator does not run while sync validation fails',
        (tester) async {
      var calls = 0;
      final key = GlobalKey<TapformTextFieldState>();
      await tester.pumpWidget(
        app(
          TapformTextField(
            key: key,
            isRequired: true,
            asyncValidator: (_) async {
              calls++;
              return null;
            },
          ),
        ),
      );
      expect(await key.currentState!.validateAsync(), isFalse);
      await tester.pumpAndSettle();
      expect(calls, 0);
    });

    testWidgets('validateForm awaits every asynchronous field', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: Column(
              children: [
                const TapformTextField(initialValue: 'ok', isRequired: true),
                TapformTextField(
                  initialValue: 'admin',
                  asyncValidator: (value) async =>
                      value == 'admin' ? 'Reserved name' : null,
                ),
              ],
            ),
          ),
        ),
      );
      final result = TapformTextField.validateForm(formKey);
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(find.text('Reserved name'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'ada');
      final second = TapformTextField.validateForm(formKey);
      await tester.pumpAndSettle();
      expect(await second, isTrue);
    });

    testWidgets('no timer or callback survives disposal', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        app(
          TapformTextField(
            validateOnChange: true,
            asyncValidator: (_) async {
              calls++;
              return null;
            },
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 0);
    });
  });

  group('typed inputs', () {
    testWidgets('email preset', (tester) async {
      await tester.pumpWidget(app(const TapformTextField.email()));
      final editable = editableOf(tester);
      expect(editable.keyboardType, TextInputType.emailAddress);
      expect(textFieldOf(tester).autofillHints, [AutofillHints.email]);
      expect(editable.autocorrect, isFalse);
      await tester.enterText(find.byType(TextField), 'a b@c.d');
      expect(find.text('ab@c.d'), findsOneWidget);
    });

    testWidgets('number preset filters input', (tester) async {
      num? number;
      await tester.pumpWidget(
        app(TapformTextField.number(onNumberChanged: (v) => number = v)),
      );
      await tester.enterText(find.byType(TextField), '12a3');
      expect(find.text('123'), findsOneWidget);
      expect(number, 123);
      expect(
        editableOf(tester).keyboardType,
        const TextInputType.numberWithOptions(),
      );
    });

    testWidgets('number preset with decimal and negative', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField.number(
            numberOptions: TapformNumberOptions(
              allowDecimal: true,
              allowNegative: true,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '-1.2.3x');
      expect(find.text('-1.23'), findsOneWidget);
      // A comma from a locale decimal keypad is the decimal separator.
      await tester.enterText(find.byType(TextField), '1,5');
      expect(find.text('1.5'), findsOneWidget);
      expect(
        editableOf(tester).keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      );
    });

    testWidgets('currency groups digits and reports minor units',
        (tester) async {
      TapformMoney? money;
      await tester.pumpWidget(
        app(TapformTextField.currency(onAmountChanged: (v) => money = v)),
      );
      expect(find.text(r'$'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '1234.5');
      expect(find.text('1,234.5'), findsOneWidget);
      expect(money!.minorUnits, 123450);
      expect(money!.decimalDigits, 2);
    });

    testWidgets('percentage reports the value and shows a % suffix',
        (tester) async {
      double? value;
      await tester.pumpWidget(
        app(TapformTextField.percentage(onPercentageChanged: (v) => value = v)),
      );
      expect(find.text('%'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '45');
      expect(value, 45);
    });

    testWidgets('phone formats for the selected country', (tester) async {
      TapformPhoneNumber? phone;
      final key = GlobalKey<TapformTextFieldState>();
      await tester.pumpWidget(
        app(
          TapformTextField.phone(
            key: key,
            phoneOptions: const TapformPhoneOptions(
              initialCountry: TapformCountry.unitedStates,
            ),
            onPhoneChanged: (v) => phone = v,
          ),
        ),
      );
      expect(key.currentState!.country, TapformCountry.unitedStates);
      expect(find.byTooltip('Country code'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '2025550123');
      expect(phone!.country, TapformCountry.unitedStates);
      expect(phone!.nationalNumber, '2025550123');
      expect(textFieldOf(tester).controller!.text, isNot('2025550123'));
    });

    testWidgets('credit card groups digits and detects the brand',
        (tester) async {
      final brands = <TapformCardBrand>[];
      await tester.pumpWidget(
        app(TapformTextField.creditCard(onCardBrandChanged: brands.add)),
      );
      await tester.enterText(find.byType(TextField), '4242424242424242');
      expect(find.text('4242 4242 4242 4242'), findsOneWidget);
      expect(brands.last, TapformCardBrand.visa);
      expect(textFieldOf(tester).autofillHints, [
        AutofillHints.creditCardNumber,
      ]);
    });

    testWidgets('credit card masks digits when unfocused', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField.creditCard(
            initialValue: '4242424242424242',
            cardOptions: TapformCardOptions(maskWhenUnfocused: true),
          ),
        ),
      );
      final editable = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      final span = editable.buildTextSpan();
      // initialValue goes through the card formatter, as if typed.
      expect(span.toPlainText(), '•••• •••• •••• 4242');
      // The controller keeps the real value.
      expect(textFieldOf(tester).controller!.text, '4242 4242 4242 4242');
    });

    testWidgets('url normalises on submit when asked', (tester) async {
      String? submitted;
      await tester.pumpWidget(
        app(
          TapformTextField.url(
            normalizeUrl: true,
            onSubmitted: (v) => submitted = v,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'example.com');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, 'https://example.com');
      expect(editableOf(tester).keyboardType, TextInputType.url);
    });

    testWidgets('consumer formatters run after preset formatters',
        (tester) async {
      await tester.pumpWidget(
        app(
          TapformTextField.email(
            inputFormatters: [
              TextInputFormatter.withFunction(
                (_, value) =>
                    value.copyWith(text: value.text.replaceAll('_', ' ')),
              ),
            ],
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'a_b');
      expect(find.text('a b'), findsOneWidget);
    });

    testWidgets('search preset has a search action and icon', (tester) async {
      await tester.pumpWidget(app(const TapformTextField.search()));
      expect(editableOf(tester).textInputAction, TextInputAction.search);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('multiline preset grows from three lines', (tester) async {
      await tester.pumpWidget(app(const TapformTextField.multiline()));
      final editable = editableOf(tester);
      expect(editable.minLines, 3);
      expect(editable.maxLines, isNull);
      expect(editable.textInputAction, TextInputAction.newline);
    });

    testWidgets('parameters override preset values', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            type: TapformTextFieldType.email,
            textInputAction: TextInputAction.go,
            keyboardType: TextInputType.text,
          ),
        ),
      );
      final editable = editableOf(tester);
      expect(editable.textInputAction, TextInputAction.go);
      expect(editable.keyboardType, TextInputType.text);
    });

    testWidgets('the type constructor equals the named constructor',
        (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(type: TapformTextFieldType.email)),
      );
      expect(editableOf(tester).keyboardType, TextInputType.emailAddress);
    });
  });

  group('password and clear', () {
    testWidgets('password toggle changes visibility and label', (tester) async {
      await tester.pumpWidget(app(const TapformTextField.password()));
      expect(editableOf(tester).obscureText, isTrue);
      expect(textFieldOf(tester).autofillHints, [AutofillHints.password]);
      expect(find.byTooltip('Show password'), findsOneWidget);

      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(editableOf(tester).obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets('strength indicator follows the text', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField.password(showStrengthIndicator: true)),
      );
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.text('Weak'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Correct-Horse-42!');
      await tester.pump();
      expect(find.text('Strong'), findsOneWidget);
    });

    testWidgets('clear empties the field, notifies and keeps focus',
        (tester) async {
      final changes = <String>[];
      var cleared = 0;
      await tester.pumpWidget(
        app(
          TapformTextField(
            showClearButton: true,
            onChanged: changes.add,
            onClear: () => cleared++,
          ),
        ),
      );
      expect(find.byTooltip('Clear text'), findsNothing);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.byTooltip('Clear text'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear text'));
      await tester.pump();
      expect(find.text('abc'), findsNothing);
      expect(changes.last, '');
      expect(cleared, 1);
      expect(editableOf(tester).focusNode.hasFocus, isTrue);
      expect(find.byTooltip('Clear text'), findsNothing);
    });

    testWidgets('clear also clears an external controller', (tester) async {
      final controller = TextEditingController(text: 'abc');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(TapformTextField(controller: controller, showClearButton: true)),
      );
      expect(find.byTooltip('Clear text'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear text'));
      await tester.pump();
      expect(controller.text, '');

      controller.text = 'again';
      await tester.pump();
      expect(find.byTooltip('Clear text'), findsOneWidget);
    });

    for (final (name, field) in [
      (
        'read-only',
        const TapformTextField(
          showClearButton: true,
          readOnly: true,
          initialValue: 'x',
        )
      ),
      (
        'disabled',
        const TapformTextField(
          showClearButton: true,
          enabled: false,
          initialValue: 'x',
        )
      ),
    ]) {
      testWidgets('clear is hidden when $name', (tester) async {
        await tester.pumpWidget(app(field));
        expect(find.byTooltip('Clear text'), findsNothing);
      });
    }
  });

  group('ownership', () {
    testWidgets('external controller and focus node survive disposal',
        (tester) async {
      final controller = TextEditingController(text: 'keep');
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        app(TapformTextField(controller: controller, focusNode: focusNode)),
      );
      await tester.pumpWidget(app(const SizedBox()));

      controller.addListener(() {});
      controller.text = 'still usable';
      focusNode.addListener(() {});
      expect(controller.text, 'still usable');
    });

    testWidgets('the internal focus node is disposed with the widget',
        (tester) async {
      await tester.pumpWidget(app(const TapformTextField()));
      final internal = editableOf(tester).focusNode;
      await tester.pumpWidget(app(const SizedBox()));
      expect(() => internal.addListener(() {}), throwsFlutterError);
    });

    testWidgets('the internal focus node is disposed when replaced',
        (tester) async {
      final external = FocusNode();
      addTearDown(external.dispose);
      await tester.pumpWidget(app(const TapformTextField()));
      final internal = editableOf(tester).focusNode;
      await tester.pumpWidget(app(TapformTextField(focusNode: external)));
      expect(() => internal.addListener(() {}), throwsFlutterError);
      expect(editableOf(tester).focusNode, same(external));
    });

    testWidgets('swapping controllers keeps text', (tester) async {
      final a = TextEditingController(text: 'from A');
      final b = TextEditingController(text: 'from B');
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      await tester.pumpWidget(app(TapformTextField(controller: a)));
      expect(find.text('from A'), findsOneWidget);

      await tester.pumpWidget(app(const TapformTextField()));
      expect(find.text('from A'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'typed');

      await tester.pumpWidget(app(TapformTextField(controller: b)));
      expect(find.text('from B'), findsOneWidget);

      await tester.pumpWidget(app(TapformTextField(controller: a)));
      expect(find.text('from A'), findsOneWidget);
    });

    testWidgets('swapping focus nodes is safe', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(app(const TapformTextField()));
      await tester.pumpWidget(app(TapformTextField(focusNode: node)));
      await tester.pumpWidget(app(const TapformTextField()));
      node.addListener(() {});
    });

    testWidgets('onFocusChanged reports focus changes', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        app(TapformTextField(onFocusChanged: changes.add)),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      expect(changes, [true, false]);
    });

    testWidgets('restores its text with a restorationId', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          restorationScopeId: 'app',
          home: Scaffold(
            body: TapformTextField(restorationId: 'name'),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'restored');
      await tester.pump();
      await tester.restartAndRestore();
      expect(find.text('restored'), findsOneWidget);
    });
  });

  group('debounce', () {
    testWidgets('fires once with the final value', (tester) async {
      final values = <String>[];
      await tester.pumpWidget(
        app(TapformTextField(onDebouncedChanged: values.add)),
      );
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump(const Duration(milliseconds: 299));
      expect(values, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(values, ['abc']);
    });

    testWidgets('a pending call is cancelled on disposal', (tester) async {
      final values = <String>[];
      await tester.pumpWidget(
        app(TapformTextField(onDebouncedChanged: values.add)),
      );
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pump(const Duration(seconds: 1));
      expect(values, isEmpty);
    });

    testWidgets('a pending call is cancelled when the duration changes',
        (tester) async {
      final values = <String>[];
      await tester.pumpWidget(
        app(TapformTextField(onDebouncedChanged: values.add)),
      );
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pumpWidget(
        app(
          TapformTextField(
            onDebouncedChanged: values.add,
            debounceDuration: const Duration(milliseconds: 50),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(values, isEmpty);
    });
  });

  group('styling', () {
    const red = Color(0xFFFF0000);
    const blue = Color(0xFF0000FF);

    testWidgets('theme style builds borders; widget style overrides it',
        (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            style: TapformTextFieldStyle(focusedBorderColor: blue),
          ),
          components: TapformComponentsTheme(
            textField: TapformTextFieldThemeData(
              style: TapformTextFieldStyle(
                borderColor: red,
                focusedBorderColor: red,
                borderRadius: BorderRadius.circular(12),
                backgroundColor: red,
              ),
            ),
          ),
        ),
      );
      final idle = borderOf(tester) as OutlineInputBorder;
      expect(idle.borderSide.color, red);
      expect(idle.borderRadius, BorderRadius.circular(12));
      final decoration = textFieldOf(tester).decoration!;
      expect(decoration.filled, isTrue);
      expect(decoration.fillColor, red);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect((borderOf(tester) as OutlineInputBorder).borderSide.color, blue);
    });

    testWidgets('instance shortcuts win over the style', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            borderColor: blue,
            style: TapformTextFieldStyle(borderColor: red),
          ),
        ),
      );
      expect((borderOf(tester) as OutlineInputBorder).borderSide.color, blue);
    });

    testWidgets('theme variant and size apply when the field sets none',
        (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(hintText: 'x'),
          components: const TapformComponentsTheme(
            textField: TapformTextFieldThemeData(
              variant: TapformTextFieldVariant.underline,
              size: TapformTextFieldSize.large,
            ),
          ),
        ),
      );
      expect(borderOf(tester), isA<UnderlineInputBorder>());
      expect(tester.getSize(find.byType(TextField)).height, 56);
    });

    testWidgets('state styles win over base values', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            errorText: 'Bad',
            style: TapformTextFieldStyle(
              borderColor: blue,
              states: {
                TapformFieldState.error: TapformTextFieldStateStyle(
                  borderColor: red,
                ),
              },
            ),
          ),
        ),
      );
      expect((borderOf(tester) as OutlineInputBorder).borderSide.color, red);
    });

    testWidgets('error beats success, warning and focus', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            errorText: 'Error',
            warningText: 'Warning',
            successText: 'Success',
            helperText: 'Helper',
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Warning'), findsNothing);
      expect(find.text('Success'), findsNothing);
      expect(find.text('Helper'), findsNothing);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('warning and success show an icon with the text',
        (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(warningText: 'Check this')),
      );
      expect(find.text('Check this'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      await tester.pumpWidget(app(const TapformTextField(successText: 'Nice')));
      await tester.pumpAndSettle();
      expect(find.text('Nice'), findsOneWidget);
    });

    testWidgets('sizes have fixed surface heights', (tester) async {
      const heights = {
        TapformTextFieldSize.extraSmall: 32.0,
        TapformTextFieldSize.small: 40.0,
        TapformTextFieldSize.medium: 48.0,
        TapformTextFieldSize.large: 56.0,
        TapformTextFieldSize.extraLarge: 64.0,
      };
      for (final MapEntry(key: size, value: height) in heights.entries) {
        await tester.pumpWidget(
          app(TapformTextField(size: size, hintText: 'x')),
        );
        expect(
          tester.getSize(find.byType(TextField)).height,
          height,
          reason: '$size',
        );
      }
    });

    testWidgets('small fields keep a 48 dp tap target', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          TapformTextField(
            size: TapformTextFieldSize.extraSmall,
            onTap: () => taps++,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(TextField));
      expect(rect.height, 32);
      // 6 dp above the visible surface is still part of the field.
      await tester.tapAt(rect.topCenter - const Offset(0, 6));
      await tester.pump();
      expect(taps, 1);
      expect(editableOf(tester).focusNode.hasFocus, isTrue);
    });

    testWidgets('shapes map to borders', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(shape: TapformTextFieldShape.pill)),
      );
      final pill = borderOf(tester) as FieldShapeBorder;
      expect(pill.shape, isA<StadiumBorder>());

      await tester.pumpWidget(
        app(const TapformTextField(shape: TapformTextFieldShape.square)),
      );
      expect(
        (borderOf(tester) as OutlineInputBorder).borderRadius,
        BorderRadius.zero,
      );
    });

    testWidgets('a custom InputBorder replaces the variant border',
        (tester) async {
      const custom = UnderlineInputBorder(borderSide: BorderSide(color: red));
      await tester.pumpWidget(
        app(const TapformTextField(enabledBorder: custom)),
      );
      expect(borderOf(tester), custom);
    });

    testWidgets('a long error wraps when errorMaxLines allows it',
        (tester) async {
      const message = 'A very long error message that does not fit on one '
          'line of a narrow text field and therefore needs to wrap';
      Future<double> errorHeight(int? maxLines) async {
        await tester.pumpWidget(
          app(
            SizedBox(
              width: 200,
              child: TapformTextField(
                errorText: message,
                errorMaxLines: maxLines,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.text(message)).height;
      }

      final oneLine = await errorHeight(1);
      final byDefault = await errorHeight(null);
      final wrapped = await errorHeight(4);
      // Errors wrap to two lines by default, so they are not cut off with
      // larger text.
      expect(byDefault, moreOrLessEquals(oneLine * 2, epsilon: 0.5));
      expect(wrapped, greaterThan(oneLine * 2));
    });

    testWidgets('every variant renders in light and dark', (tester) async {
      for (final brightness in Brightness.values) {
        for (final variant in TapformTextFieldVariant.values) {
          await tester.pumpWidget(
            app(
              SingleChildScrollView(
                child: Column(
                  children: [
                    for (final type in TapformTextFieldType.values)
                      TapformTextField(
                        type: type,
                        variant: variant,
                        label: type.name,
                        helperText: 'Helper',
                      ),
                    TapformTextField(
                      variant: variant,
                      label: 'Disabled',
                      enabled: false,
                    ),
                    TapformTextField(
                      variant: variant,
                      label: 'Error',
                      errorText: 'Error',
                    ),
                    TapformTextField(
                      variant: variant,
                      label: 'Loading',
                      isLoading: true,
                    ),
                  ],
                ),
              ),
              brightness: brightness,
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: '$variant');
        }
      }
    });

    testWidgets('variant constructors set the variant', (tester) async {
      await tester.pumpWidget(app(const TapformTextField.underline()));
      expect(borderOf(tester), isA<UnderlineInputBorder>());
      await tester.pumpWidget(app(const TapformTextField.pill()));
      expect(
          (borderOf(tester) as FieldShapeBorder).shape, isA<StadiumBorder>());
    });
  });

  group('motion', () {
    testWidgets('the error shake runs on failed validation only',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: const TapformTextField(isRequired: true),
          ),
        ),
      );
      final before = tester.getTopLeft(find.byType(TextField)).dx;
      formKey.currentState!.validate();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getTopLeft(find.byType(TextField)).dx, isNot(before));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(TextField)).dx, before);
    });

    testWidgets('reduced motion disables the shake', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: const TapformTextField(isRequired: true),
          ),
          disableAnimations: true,
        ),
      );
      final before = tester.getTopLeft(find.byType(TextField)).dx;
      formKey.currentState!.validate();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getTopLeft(find.byType(TextField)).dx, before);
      // Only InputDecorator's own fixed 167 ms border transition remains,
      // which Flutter does not shorten for reduced motion.
      await tester.pump(const Duration(milliseconds: 167));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('enableErrorShake false disables the shake', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        app(
          Form(
            key: formKey,
            child: const TapformTextField(
              isRequired: true,
              enableErrorShake: false,
            ),
          ),
        ),
      );
      final before = tester.getTopLeft(find.byType(TextField)).dx;
      formKey.currentState!.validate();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getTopLeft(find.byType(TextField)).dx, before);
    });

    testWidgets('an animated gradient only runs while focused', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField.gradient(
            motion: TapformTextFieldMotion(animateGradient: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('accessibility and internationalisation', () {
    testWidgets('label, required state and error reach semantics',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          const TapformTextField(
            label: 'Email',
            isRequired: true,
            errorText: 'Enter a valid email',
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('Email')),
        findsWidgets,
      );
      expect(find.bySemanticsLabel(RegExp('required')), findsWidgets);
      expect(find.text('Enter a valid email'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('renders right-to-left with icons mirrored', (tester) async {
      await tester.pumpWidget(
        app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: TapformTextField.search(label: 'بحث', showClearButton: true),
          ),
        ),
      );
      final field = tester.getRect(find.byType(TextField));
      final icon = tester.getRect(find.byIcon(Icons.search));
      expect(icon.center.dx, greaterThan(field.center.dx));
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text scales without overflow', (tester) async {
      await tester.pumpWidget(
        app(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 320,
              child: Column(
                children: [
                  for (final size in TapformTextFieldSize.values)
                    TapformTextField(
                      size: size,
                      label: 'Label',
                      helperText: 'A helper text that is long enough to wrap',
                      showClearButton: true,
                      initialValue: 'Value',
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Khmer text and labels render', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            label: 'ឈ្មោះ',
            hintText: 'បញ្ចូលឈ្មោះរបស់អ្នក',
            helperText: 'ជំនួយ',
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'សួស្តី');
      expect(find.text('សួស្តី'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the counter announces characters used', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(maxLength: 10, showCounter: true)),
      );
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.text('3/10'), findsOneWidget);
    });
  });
}
