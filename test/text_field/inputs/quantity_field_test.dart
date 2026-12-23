import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../../helpers/app.dart';

/// Hosts a field whose value is stored here, like a real caller.
class _Host extends StatefulWidget {
  const _Host({
    required this.initial,
    required this.log,
    this.min = 0,
    this.max,
    this.step = 1,
    this.validator,
    this.focusNode,
  });

  final int initial;
  final List<int> log;
  final int min;
  final int? max;
  final int step;
  final FormFieldValidator<int>? validator;
  final FocusNode? focusNode;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int value = widget.initial;

  void setValue(int next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TapformQuantityField(
          label: 'Quantity',
          value: value,
          min: widget.min,
          max: widget.max,
          step: widget.step,
          validator: widget.validator,
          focusNode: widget.focusNode,
          autovalidateMode: widget.validator == null
              ? null
              : AutovalidateMode.onUserInteraction,
          onChanged: (next) {
            widget.log.add(next);
            setState(() => value = next);
          },
        ),
        const TextField(key: Key('other')),
      ],
    );
  }
}

Finder _button(String label) => find.bySemanticsLabel(label);

Finder get _decrease => find.byWidgetPredicate(
      (w) => w is TapformButton && w.semanticLabel == 'Decrease',
    );

Finder get _increase => find.byWidgetPredicate(
      (w) => w is TapformButton && w.semanticLabel == 'Increase',
    );

String _text(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byType(TapformQuantityField),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

Finder get _input => find.descendant(
      of: find.byType(TapformQuantityField),
      matching: find.byType(EditableText),
    );

void main() {
  testWidgets('buttons step and clamp', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 8, max: 10, step: 3, log: log)));
    expect(_text(tester), '8');
    await tester.tap(_increase);
    await tester.pump();
    expect(log, [10]);
    expect(_text(tester), '10');
    await tester.tap(_decrease);
    await tester.pump();
    expect(log, [10, 7]);
  });

  testWidgets('buttons are disabled at the limits', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 0, max: 1, log: log)));
    expect(tester.widget<TapformButton>(_decrease).onPressed, isNull);
    expect(tester.widget<TapformButton>(_increase).onPressed, isNotNull);
    await tester.tap(_increase);
    await tester.pump();
    expect(tester.widget<TapformButton>(_increase).onPressed, isNull);
    expect(tester.widget<TapformButton>(_decrease).onPressed, isNotNull);
  });

  testWidgets('long press repeats and stops at max', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 0, max: 20, log: log)));
    final gesture = await tester.startGesture(tester.getCenter(_increase));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    expect(log, [1]);
    await tester.pump(const Duration(milliseconds: 120));
    expect(log, [1, 2]);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(log.last, 20);
    expect(log.where((v) => v == 20), hasLength(1));
    await gesture.up();
    await tester.pump();
  });

  testWidgets('releasing the long press stops the repeat', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 0, log: log)));
    final gesture = await tester.startGesture(tester.getCenter(_increase));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.up();
    final count = log.length;
    await tester.pump(const Duration(seconds: 1));
    expect(log.length, count);
  });

  testWidgets('typed values in range are reported as typed', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 1, max: 50, log: log)));
    await tester.enterText(_input, '42');
    await tester.pump();
    expect(log, [42]);
    // Out of range is not reported until submitted.
    await tester.enterText(_input, '420');
    await tester.pump();
    expect(log, [42]);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(_text(tester), '50');
    expect(log, [42, 50]);
  });

  testWidgets('focus loss clamps and restores invalid text', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 5, min: 2, max: 9, log: log)));
    await tester.enterText(_input, '1');
    await tester.pump();
    expect(log, isEmpty);
    await tester.tap(find.byKey(const Key('other')));
    await tester.pump();
    expect(_text(tester), '2');
    expect(log, [2]);

    await tester.enterText(_input, '');
    await tester.pump();
    await tester.tap(find.byKey(const Key('other')));
    await tester.pump();
    expect(_text(tester), '2');
    expect(log, [2]);
  });

  testWidgets('external value changes update the text', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 3, log: log)));
    tester.state<_HostState>(find.byType(_Host)).setValue(12);
    await tester.pump();
    expect(_text(tester), '12');
  });

  testWidgets('disabled when onChanged is null', (tester) async {
    await tester.pumpWidget(
      app(const TapformQuantityField(value: 3, onChanged: null)),
    );
    expect(tester.widget<TapformButton>(_decrease).onPressed, isNull);
    expect(tester.widget<TapformButton>(_increase).onPressed, isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });

  testWidgets('validator gets the typed value', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(
      app(
        _Host(
          initial: 1,
          log: log,
          validator: (value) =>
              value != null && value.isOdd ? null : 'Must be odd',
        ),
      ),
    );
    await tester.enterText(_input, '4');
    await tester.pumpAndSettle();
    expect(find.text('Must be odd'), findsOneWidget);
    await tester.enterText(_input, '5');
    await tester.pumpAndSettle();
    expect(find.text('Must be odd'), findsNothing);
  });

  testWidgets('saves the value in a form', (tester) async {
    final formKey = GlobalKey<FormState>();
    int? saved;
    await tester.pumpWidget(
      app(
        Form(
          key: formKey,
          child: TapformQuantityField(
            value: 7,
            onChanged: (_) {},
            onSaved: (value) => saved = value,
          ),
        ),
      ),
    );
    formKey.currentState!.save();
    expect(saved, 7);
  });

  testWidgets('arrow keys step', (tester) async {
    final log = <int>[];
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      app(_Host(initial: 5, log: log, focusNode: focusNode)),
    );
    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(log, [6, 5, 4]);
  });

  testWidgets('negative values only when min is negative', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 0, min: -5, log: log)));
    await tester.enterText(_input, '-3');
    await tester.pump();
    expect(log, [-3]);

    final other = <int>[];
    await tester.pumpWidget(app(_Host(initial: 0, log: other)));
    await tester.enterText(_input, '-3');
    await tester.pump();
    expect(_text(tester), isNot(contains('-')));
  });

  testWidgets('announces the value after a button press', (tester) async {
    final handle = tester.ensureSemantics();
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 2, log: log)));
    expect(_button('Increase'), findsOneWidget);
    await tester.tap(_increase);
    await tester.pump();
    final node = tester.getSemantics(
      find
          .ancestor(
            of: find.byType(TapformTextField),
            matching: find.byType(Semantics),
          )
          .first,
    );
    // ignore: deprecated_member_use
    expect(node, containsSemantics(isLiveRegion: true, value: '3'));
    handle.dispose();
  });

  testWidgets('does not dispose a caller focus node', (tester) async {
    final focusNode = FocusNode();
    await tester.pumpWidget(
      app(TapformQuantityField(
          value: 1, onChanged: (_) {}, focusNode: focusNode)),
    );
    await tester.pumpWidget(app(const SizedBox()));
    focusNode.requestFocus();
    focusNode.dispose();
  });

  for (final size in TapformTextFieldSize.values) {
    testWidgets('renders at ${size.name} without overflow', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 200,
            child: TapformQuantityField(
              value: 1,
              size: size,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_increase).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    });
  }
}
