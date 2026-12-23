import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../../helpers/app.dart';

Finder get _input => find.byType(TextField);

TextField _textField(WidgetTester tester) => tester.widget<TextField>(_input);

void main() {
  testWidgets('defaults: 4 hidden cells, no paste, no autofill', (
    tester,
  ) async {
    await tester.pumpWidget(app(const TapformPinField()));
    expect(find.byType(InputDecorator), findsNWidgets(4));
    final field = _textField(tester);
    expect(field.obscureText, isTrue);
    expect(field.enableInteractiveSelection, isFalse);
    expect(field.autofillHints, isNull);
    expect(field.keyboardType, TextInputType.number);
  });

  testWidgets('hides digits behind the obscuring character', (tester) async {
    await tester.pumpWidget(app(const TapformPinField()));
    await tester.enterText(_input, '1234');
    await tester.pumpAndSettle();
    expect(find.text('•'), findsNWidgets(4));
    for (final digit in ['1', '2', '3', '4']) {
      expect(find.text(digit), findsNothing);
    }
  });

  testWidgets('obscuringWidget replaces the character', (tester) async {
    await tester.pumpWidget(
      app(
        const TapformPinField(
          initialValue: '12',
          obscuringWidget: Icon(Icons.circle, size: 12),
        ),
      ),
    );
    expect(find.byIcon(Icons.circle), findsNWidgets(2));
    expect(find.text('•'), findsNothing);
  });

  testWidgets('obscureText false shows the digits', (tester) async {
    await tester.pumpWidget(
      app(const TapformPinField(initialValue: '42', obscureText: false)),
    );
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('allowPaste enables the selection toolbar', (tester) async {
    await tester.pumpWidget(app(const TapformPinField(allowPaste: true)));
    expect(_textField(tester).enableInteractiveSelection, isTrue);
  });

  testWidgets('completes once with the PIN', (tester) async {
    final completed = <String>[];
    await tester.pumpWidget(
      app(TapformPinField(length: 6, onCompleted: completed.add)),
    );
    await tester.enterText(_input, '12345');
    await tester.pump();
    expect(completed, isEmpty);
    await tester.enterText(_input, '123456');
    await tester.pump();
    expect(completed, ['123456']);
  });

  testWidgets('semantics never expose the PIN', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(const TapformPinField(initialValue: '9876')));
    final node = tester.getSemantics(_input);
    expect(node.label, contains('PIN'));
    expect(node.hint, contains('4 digits'));
    expect(node.value, isNot(contains('9')));
    expect(node.value, isNot(contains('8')));
    // ignore: deprecated_member_use
    expect(node, containsSemantics(isObscured: true));
    expect(find.bySemanticsLabel(RegExp('9')), findsNothing);
    handle.dispose();
  });

  testWidgets('label replaces the default semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(const TapformPinField(label: 'Card PIN', isRequired: true)),
    );
    expect(tester.getSemantics(_input).label, contains('Card PIN'));
    expect(find.textContaining('Card PIN', findRichText: true), findsOneWidget);
    handle.dispose();
  });

  testWidgets('validator gets the PIN', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      app(
        Form(
          key: formKey,
          child: TapformPinField(
            validator: TapformValidators.pin(4, 'Enter 4 digits'),
          ),
        ),
      ),
    );
    await tester.enterText(_input, '12');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Enter 4 digits'), findsOneWidget);
    await tester.enterText(_input, '1234');
    expect(formKey.currentState!.validate(), isTrue);
  });
}
