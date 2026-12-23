import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

TextField textFieldOf(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

EditableText editableOf(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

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
      await tester.pump();
      expect(find.text('Name is required'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Ada');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Name is required'), findsNothing);
    });

    testWidgets('errorText overrides the validator', (tester) async {
      await tester.pumpWidget(
        app(
          TapformTextField(
            errorText: 'Taken',
            validator: (_) => null,
          ),
        ),
      );
      expect(find.text('Taken'), findsOneWidget);
    });

    testWidgets('errorText can be set and cleared after the first build',
        (tester) async {
      await tester.pumpWidget(app(const TapformTextField()));
      expect(find.text('Server error'), findsNothing);
      await tester
          .pumpWidget(app(const TapformTextField(errorText: 'Server error')));
      expect(find.text('Server error'), findsOneWidget);
      await tester.pumpWidget(app(const TapformTextField()));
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
  });

  group('presets', () {
    testWidgets('email preset', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(type: TapformTextFieldType.email)),
      );
      final editable = editableOf(tester);
      expect(editable.keyboardType, TextInputType.emailAddress);
      expect(textFieldOf(tester).autofillHints, [AutofillHints.email]);
      expect(editable.autocorrect, isFalse);
      await tester.enterText(find.byType(TextField), 'a b@c.d');
      expect(find.text('ab@c.d'), findsOneWidget);
    });

    testWidgets('numeric preset filters input', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(type: TapformTextFieldType.numeric)),
      );
      await tester.enterText(find.byType(TextField), '12a3');
      expect(find.text('123'), findsOneWidget);
      expect(
        editableOf(tester).keyboardType,
        const TextInputType.numberWithOptions(),
      );
    });

    testWidgets('numeric preset with decimal and negative', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            type: TapformTextFieldType.numeric,
            allowDecimal: true,
            allowNegative: true,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '-1.2.3x');
      expect(find.text('-1.23'), findsOneWidget);
      // A comma from a locale decimal keypad is the decimal separator, not
      // a character to drop (which would silently turn 1,5 into 15).
      await tester.enterText(find.byType(TextField), '1,5');
      expect(find.text('1.5'), findsOneWidget);
      expect(
        editableOf(tester).keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      );
    });

    testWidgets('consumer formatters run after preset formatters',
        (tester) async {
      await tester.pumpWidget(
        app(
          TapformTextField(
            type: TapformTextFieldType.email,
            inputFormatters: [
              TextInputFormatter.withFunction(
                (_, value) => value.copyWith(
                  text: value.text.replaceAll('_', ' '),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'a_b');
      // If the consumer formatter ran first, the preset would strip the space.
      expect(find.text('a b'), findsOneWidget);
    });

    testWidgets('search preset has a search action and icon', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(type: TapformTextFieldType.search)),
      );
      expect(editableOf(tester).textInputAction, TextInputAction.search);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('multiline preset grows from three lines', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(type: TapformTextFieldType.multiline)),
      );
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
  });

  group('password and clear', () {
    testWidgets('password toggle changes visibility and label', (tester) async {
      await tester.pumpWidget(
        app(const TapformTextField(type: TapformTextFieldType.password)),
      );
      expect(editableOf(tester).obscureText, isTrue);
      expect(textFieldOf(tester).autofillHints, [AutofillHints.password]);
      expect(find.byTooltip('Show password'), findsOneWidget);

      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(editableOf(tester).obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets('clear empties the field, notifies and keeps focus',
        (tester) async {
      final changes = <String>[];
      await tester.pumpWidget(
        app(TapformTextField(showClearButton: true, onChanged: changes.add)),
      );
      expect(find.byTooltip('Clear text'), findsNothing);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.byTooltip('Clear text'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear text'));
      await tester.pump();
      expect(find.text('abc'), findsNothing);
      expect(changes.last, '');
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

      // Programmatic changes to the controller update the clear button.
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

      // Using a disposed ChangeNotifier would throw.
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
      // A disposed ChangeNotifier throws when used in debug mode.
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

      // external -> internal: the text is copied.
      await tester.pumpWidget(app(const TapformTextField()));
      expect(find.text('from A'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'typed');

      // internal -> external: the new controller's text is shown.
      await tester.pumpWidget(app(TapformTextField(controller: b)));
      expect(find.text('from B'), findsOneWidget);

      // external -> external.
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
    testWidgets('theme style builds borders; widget style overrides it',
        (tester) async {
      const red = Color(0xFFFF0000);
      const blue = Color(0xFF0000FF);
      await tester.pumpWidget(
        app(
          const TapformTextField(
            style: TapformTextFieldStyle(focusedBorderColor: blue),
          ),
          components: const TapformComponentsTheme(
            textField: TapformTextFieldStyle(
              borderColor: red,
              focusedBorderColor: red,
              borderRadius: 12,
              fillColor: red,
            ),
          ),
        ),
      );
      final decoration = textFieldOf(tester).decoration!;
      final enabled = decoration.enabledBorder! as OutlineInputBorder;
      expect(enabled.borderSide.color, red);
      expect(enabled.borderRadius, BorderRadius.circular(12));
      expect(
        (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
        blue,
      );
      expect(decoration.filled, isTrue);
      expect(decoration.fillColor, red);
    });

    testWidgets('errorMaxLines and helperMaxLines reach the decoration',
        (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            helperText: 'help',
            errorMaxLines: 3,
            helperMaxLines: 2,
          ),
        ),
      );
      final decoration = textFieldOf(tester).decoration!;
      expect(decoration.errorMaxLines, 3);
      expect(decoration.helperMaxLines, 2);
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
              child:
                  TapformTextField(errorText: message, errorMaxLines: maxLines),
            ),
          ),
        );
        return tester.getSize(find.text(message)).height;
      }

      final oneLine = await errorHeight(null);
      final wrapped = await errorHeight(4);
      expect(wrapped, greaterThan(oneLine * 2));
    });

    testWidgets('without border settings the app theme decides',
        (tester) async {
      await tester.pumpWidget(app(const TapformTextField()));
      final decoration = textFieldOf(tester).decoration!;
      expect(decoration.enabledBorder, isNull);
      expect(decoration.border, isNull);
    });

    testWidgets('underline and none border types', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(
            style: TapformTextFieldStyle(
                borderType: TapformInputBorderType.underline),
          ),
        ),
      );
      expect(
        textFieldOf(tester).decoration!.enabledBorder,
        isA<UnderlineInputBorder>(),
      );
      await tester.pumpWidget(
        app(
          const TapformTextField(
            style:
                TapformTextFieldStyle(borderType: TapformInputBorderType.none),
          ),
        ),
      );
      expect(textFieldOf(tester).decoration!.enabledBorder, InputBorder.none);
    });
  });
}
