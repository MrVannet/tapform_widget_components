import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

/// Hosts a stepper whose value is stored in the test, like an app would.
class _Host extends StatefulWidget {
  const _Host({
    super.key,
    required this.initial,
    this.min = 0,
    this.max,
    this.step = 1,
    this.formatter,
    this.log,
    this.enabled = true,
  });

  final int initial;
  final int min;
  final int? max;
  final int step;
  final TapformQuantityFormatter? formatter;
  final List<int>? log;
  final bool enabled;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return TapformQuantityStepper(
      value: value,
      min: widget.min,
      max: widget.max,
      step: widget.step,
      formatter: widget.formatter,
      onChanged: widget.enabled
          ? (next) {
              widget.log?.add(next);
              setState(() => value = next);
            }
          : null,
    );
  }
}

Finder get decrement => find.bySemanticsLabel('Decrease');
Finder get increment => find.bySemanticsLabel('Increase');

ButtonStyleButton buttonFor(WidgetTester tester, String label) => tester.widget(
      find.ancestor(
        of: find.bySemanticsLabel(label),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );

void main() {
  testWidgets('increments and decrements by step', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 4, step: 2, log: log)));
    expect(find.text('4'), findsOneWidget);
    await tester.tap(increment);
    await tester.pumpAndSettle();
    expect(find.text('6'), findsOneWidget);
    await tester.tap(decrement);
    await tester.tap(decrement);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(log, [6, 4, 2]);
  });

  testWidgets('clamps to the limits and disables at them', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(
      app(_Host(initial: 9, min: 1, max: 10, step: 2, log: log)),
    );
    await tester.tap(increment);
    await tester.pumpAndSettle();
    expect(log, [10]);
    expect(buttonFor(tester, 'Increase').onPressed, isNull);
    expect(buttonFor(tester, 'Decrease').onPressed, isNotNull);

    await tester.pumpWidget(
        app(_Host(key: UniqueKey(), initial: 1, min: 1, max: 10, log: log)));
    expect(buttonFor(tester, 'Decrease').onPressed, isNull);
  });

  testWidgets('a null onChanged disables both buttons', (tester) async {
    await tester.pumpWidget(app(const _Host(initial: 3, enabled: false)));
    expect(buttonFor(tester, 'Increase').onPressed, isNull);
    expect(buttonFor(tester, 'Decrease').onPressed, isNull);
  });

  testWidgets('the formatter controls display and semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(_Host(initial: 3, formatter: (v) => '$v pcs')),
    );
    expect(find.text('3 pcs'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Quantity')),
      matchesSemantics(label: 'Quantity', value: '3 pcs', isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('long press repeats until release and stops at the limit',
      (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 0, max: 100, log: log)));
    final gesture = await tester.startGesture(tester.getCenter(increment));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    expect(log, [1]);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    final whileHeld = log.length;
    expect(whileHeld, greaterThan(5));
    await gesture.up();
    await tester.pump(const Duration(seconds: 1));
    expect(log.length, whileHeld);
    await tester.pumpAndSettle();

    final capped = <int>[];
    await tester.pumpWidget(
        app(_Host(key: UniqueKey(), initial: 0, max: 3, log: capped)));
    final hold = await tester.startGesture(tester.getCenter(increment));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(capped, [1, 2, 3]);
    await hold.up();
    await tester.pumpAndSettle();
  });

  testWidgets('removing the stepper mid-repeat cancels the timer',
      (tester) async {
    await tester.pumpWidget(app(const _Host(initial: 0)));
    final gesture = await tester.startGesture(tester.getCenter(increment));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await tester.pumpWidget(app(const SizedBox()));
    await gesture.up();
    // A leftover periodic timer would fail the test here.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('invalid configuration fails assertions', (tester) async {
    expect(
      () => TapformQuantityStepper(value: 0, step: 0, onChanged: (_) {}),
      throwsAssertionError,
    );
    expect(
      () => TapformQuantityStepper(value: 0, min: 5, max: 2, onChanged: null),
      throwsAssertionError,
    );
    expect(
      () => TapformQuantityStepper(value: 11, max: 10, onChanged: null),
      throwsAssertionError,
    );
    expect(
      () => TapformQuantityStepper(value: -1, onChanged: null),
      throwsAssertionError,
    );
  });

  testWidgets('custom icons, labels and button style apply', (tester) async {
    await tester.pumpWidget(
      app(
        TapformQuantityStepper(
          value: 1,
          onChanged: (_) {},
          decrementIcon: const Icon(Icons.exposure_neg_1),
          incrementIcon: const Icon(Icons.exposure_plus_1),
          decrementSemanticLabel: 'Fewer',
          incrementSemanticLabel: 'More',
          variant: TapformButtonVariant.outlined,
          shape: TapformButtonShape.rounded,
          buttonStyle: const TapformButtonStyle(borderRadius: 6),
          decoration: BoxDecoration(border: Border.all()),
          padding: const EdgeInsets.all(4),
        ),
      ),
    );
    expect(find.byIcon(Icons.exposure_neg_1), findsOneWidget);
    expect(find.byIcon(Icons.exposure_plus_1), findsOneWidget);
    expect(find.bySemanticsLabel('Fewer'), findsOneWidget);
    expect(find.bySemanticsLabel('More'), findsOneWidget);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.bySemanticsLabel('Fewer'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(
      (material.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(6),
    );
  });

  testWidgets('the value change is instant with reduced motion',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: Center(child: _Host(initial: 1))),
        ),
      ),
    );
    await tester.tap(increment);
    await tester.pump();
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('fits a narrow layout at large text sizes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                child: TapformQuantityStepper(
                  value: 12345,
                  onChanged: (_) {},
                  size: TapformButtonSize.medium,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard users can tab to both buttons', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(app(_Host(initial: 5, log: log)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, [4, 5]);
  });
}
