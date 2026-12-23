import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/inputs/tapform_code_field.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../../helpers/app.dart';

Finder get _input => find.byType(TextField);

TextField _textField(WidgetTester tester) => tester.widget<TextField>(_input);

/// The characters drawn in the cells, in order.
List<String> _cellTexts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
          of: find.byType(InputDecorator), matching: find.byType(Text)),
    )
    .map((text) => text.data ?? '')
    .toList();

void main() {
  group('CodeInputFormatter', () {
    test('keeps digits only and truncates', () {
      const formatter = CodeInputFormatter(length: 6, allowLetters: false);
      expect(formatter.filter('Code: 123-456 789'), '123456');
      expect(formatter.filter('abc'), '');
    });

    test('upper-cases letters when allowed', () {
      const formatter = CodeInputFormatter(length: 4, allowLetters: true);
      expect(formatter.filter('a1-b2c3'), 'A1B2');
    });
  });

  testWidgets('renders one cell per character of length', (tester) async {
    await tester.pumpWidget(app(const TapformOtpField()));
    expect(find.byType(InputDecorator), findsNWidgets(6));
    await tester.pumpWidget(app(const TapformOtpField(length: 4)));
    expect(find.byType(InputDecorator), findsNWidgets(4));
  });

  testWidgets('cells are square and as high as the size', (tester) async {
    await tester.pumpWidget(
      app(const TapformOtpField(size: TapformTextFieldSize.large)),
    );
    final size = tester.getSize(find.byType(InputDecorator).first);
    expect(size, const Size(56, 56));
  });

  testWidgets('typing fills the cells and completes once', (tester) async {
    final changes = <String>[];
    final completed = <String>[];
    await tester.pumpWidget(
      app(
        TapformOtpField(
          onChanged: changes.add,
          onCompleted: completed.add,
        ),
      ),
    );
    await tester.enterText(_input, '123');
    await tester.pumpAndSettle();
    expect(_cellTexts(tester), ['1', '2', '3']);
    expect(completed, isEmpty);

    await tester.enterText(_input, '123456');
    await tester.pumpAndSettle();
    expect(_cellTexts(tester), ['1', '2', '3', '4', '5', '6']);
    expect(completed, ['123456']);

    // Typing more does not change a full code or complete it again.
    await tester.enterText(_input, '1234567');
    await tester.pump();
    expect(_textField(tester).controller!.text, '123456');
    expect(completed, ['123456']);

    // Backspace empties the last cell; refilling completes again.
    await tester.enterText(_input, '12345');
    await tester.pumpAndSettle();
    expect(_cellTexts(tester), ['1', '2', '3', '4', '5']);
    await tester.enterText(_input, '123459');
    await tester.pump();
    expect(completed, ['123456', '123459']);
    expect(changes.last, '123459');
  });

  testWidgets('backspace key removes the last character', (tester) async {
    final controller = TextEditingController(text: '1234');
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(TapformOtpField(controller: controller)));
    await tester.tap(_input);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(controller.text, '123');
    expect(_cellTexts(tester), ['1', '2', '3']);
  });

  testWidgets('the caret is kept after the last character', (tester) async {
    final controller = TextEditingController(text: '1234');
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(TapformOtpField(controller: controller)));
    controller.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();
    expect(controller.selection, const TextSelection.collapsed(offset: 4));
  });

  testWidgets('pasting keeps the first valid characters', (tester) async {
    final completed = <String>[];
    await tester.pumpWidget(app(TapformOtpField(onCompleted: completed.add)));
    // A paste arrives as an edit with the whole clipboard text.
    await tester.enterText(_input, 'Your code: 987-654, valid 10 min');
    await tester.pump();
    expect(_textField(tester).controller!.text, '987654');
    expect(completed, ['987654']);
  });

  testWidgets('paste through the clipboard', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': '246810'};
        }
        if (call.method == 'Clipboard.hasStrings') {
          return <String, dynamic>{'value': true};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final completed = <String>[];
    await tester.pumpWidget(app(TapformOtpField(onCompleted: completed.add)));
    await tester.tap(_input);
    await tester.pump();
    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    await editable.pasteText(SelectionChangedCause.keyboard);
    await tester.pump();
    expect(_textField(tester).controller!.text, '246810');
    expect(_cellTexts(tester), ['2', '4', '6', '8', '1', '0']);
    expect(completed, ['246810']);
  });

  testWidgets('letters are rejected by default', (tester) async {
    await tester.pumpWidget(app(const TapformOtpField()));
    await tester.enterText(_input, 'ab1c');
    await tester.pump();
    expect(_textField(tester).controller!.text, '1');
    expect(_textField(tester).keyboardType, TextInputType.number);
  });

  testWidgets('allowLetters accepts upper-cased letters', (tester) async {
    await tester.pumpWidget(app(const TapformOtpField(allowLetters: true)));
    await tester.enterText(_input, 'ab1c');
    await tester.pump();
    expect(_textField(tester).controller!.text, 'AB1C');
    expect(_cellTexts(tester), ['A', 'B', '1', 'C']);
  });

  testWidgets('defaults to SMS code autofill and paste', (tester) async {
    await tester.pumpWidget(app(const TapformOtpField()));
    final field = _textField(tester);
    expect(field.autofillHints, [AutofillHints.oneTimeCode]);
    expect(field.enableInteractiveSelection, isTrue);
    expect(field.obscureText, isFalse);
    expect(field.showCursor, isFalse);
  });

  testWidgets('shows error and success messages', (tester) async {
    await tester.pumpWidget(
      app(const TapformOtpField(errorText: 'Wrong code')),
    );
    expect(find.text('Wrong code'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    await tester
        .pumpWidget(app(const TapformOtpField(successText: 'Verified')));
    await tester.pumpAndSettle();
    expect(find.text('Verified'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('validates in a form, shakes, saves and resets', (tester) async {
    final formKey = GlobalKey<FormState>();
    String? saved;
    final changes = <String>[];
    await tester.pumpWidget(
      app(
        Form(
          key: formKey,
          child: TapformOtpField(
            isRequired: true,
            initialValue: '12',
            validator: TapformValidators.otp(6, 'Enter all 6 digits'),
            onSaved: (value) => saved = value,
            onChanged: changes.add,
          ),
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Enter all 6 digits'), findsOneWidget);

    await tester.enterText(_input, '');
    await tester.pump();
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsOneWidget);

    await tester.enterText(_input, '123456');
    await tester.pump();
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, '123456');

    formKey.currentState!.reset();
    await tester.pump();
    expect(_textField(tester).controller!.text, '12');
    expect(changes.last, '12');
    expect(_cellTexts(tester), ['1', '2']);
  });

  testWidgets('semantics: one text field with label and hint', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(const TapformOtpField(initialValue: '12')));
    final node = tester.getSemantics(_input);
    expect(node.label, contains('Verification code'));
    expect(node.hint, contains('6 digits'));
    expect(node.value, '12');
    // containsSemantics is deprecated after 3.40, but its replacement
    // isSemantics does not exist on the supported 3.27 floor.
    // ignore: deprecated_member_use
    expect(node, containsSemantics(isTextField: true));
    // The cells are not read separately.
    expect(find.bySemanticsLabel('1'), findsNothing);
    handle.dispose();
  });

  testWidgets('semantics: an obscured code is not read', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(const TapformOtpField(initialValue: '1234', obscureText: true)),
    );
    final node = tester.getSemantics(_input);
    expect(node.value, isNot(contains('1234')));
    // ignore: deprecated_member_use
    expect(node, containsSemantics(isObscured: true));
    expect(find.text('1'), findsNothing);
    expect(find.text('•'), findsNWidgets(4));
    handle.dispose();
  });

  testWidgets('tapping the field focuses it and marks the active cell', (
    tester,
  ) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      app(TapformOtpField(focusNode: focusNode, initialValue: '12')),
    );
    await tester.tap(find.byType(InputDecorator).last);
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    final decorators =
        tester.widgetList<InputDecorator>(find.byType(InputDecorator)).toList();
    expect(decorators[2].isFocused, isTrue);
    expect(decorators.where((d) => d.isFocused), hasLength(1));
  });

  testWidgets('disabled field does not accept input', (tester) async {
    await tester.pumpWidget(app(const TapformOtpField(enabled: false)));
    expect(_textField(tester).enabled, isFalse);
    expect(_textField(tester).autofillHints, isNull);
  });

  for (final variant in [
    TapformTextFieldVariant.outlined,
    TapformTextFieldVariant.filled,
    TapformTextFieldVariant.underline,
    TapformTextFieldVariant.glass,
    TapformTextFieldVariant.gradient,
    TapformTextFieldVariant.neumorphic,
    TapformTextFieldVariant.pill,
    TapformTextFieldVariant.minimal,
  ]) {
    testWidgets('renders the ${variant.name} variant', (tester) async {
      await tester.pumpWidget(
        app(
          TapformOtpField(
            variant: variant,
            label: 'Code',
            initialValue: '12',
            autofocus: true,
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        app(
          TapformOtpField(variant: variant, errorText: 'Wrong'),
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('right-to-left fills from the right', (tester) async {
    await tester.pumpWidget(
      app(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: TapformOtpField(initialValue: '12', length: 4),
        ),
      ),
    );
    final first = tester.getCenter(find.text('1'));
    final second = tester.getCenter(find.text('2'));
    expect(first.dx, greaterThan(second.dx));
  });

  testWidgets('2x text at 320 px does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: Padding(
            padding: EdgeInsets.all(8),
            child: TapformOtpField(
              label: 'Verification code',
              initialValue: '123456',
              helperText: 'Sent by SMS',
              size: TapformTextFieldSize.extraLarge,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final width = tester.getSize(find.byType(InputDecorator).first).width;
    expect(width, lessThan(64));
  });

  testWidgets('does not dispose a caller controller or focus node', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    await tester.pumpWidget(
      app(TapformOtpField(controller: controller, focusNode: focusNode)),
    );
    await tester.pumpWidget(app(const SizedBox()));
    controller.text = '1';
    focusNode.requestFocus();
    controller.dispose();
    focusNode.dispose();
  });

  testWidgets('swapping controllers keeps working', (tester) async {
    final controller = TextEditingController(text: '99');
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(const TapformOtpField(initialValue: '12')));
    await tester.pumpWidget(app(TapformOtpField(controller: controller)));
    await tester.pumpAndSettle();
    expect(_cellTexts(tester), ['9', '9']);
    await tester.pumpWidget(app(const TapformOtpField()));
    await tester.pumpAndSettle();
    expect(_cellTexts(tester), ['9', '9']);
  });
}
