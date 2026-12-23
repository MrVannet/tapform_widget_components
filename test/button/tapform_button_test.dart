import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

const red = Color(0xFFFF0000);
const green = Color(0xFF00FF00);
const blue = Color(0xFF0000FF);

Material materialOf(WidgetTester tester, Finder button) => tester.widget(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );

Finder get indicator => find.byType(CircularProgressIndicator);

void main() {
  group('rendering', () {
    testWidgets('each variant renders the matching Material button',
        (tester) async {
      await tester.pumpWidget(
        app(
          Column(
            children: [
              TapformButton(label: 'F', onPressed: () {}),
              TapformButton(
                label: 'O',
                variant: TapformButtonVariant.outlined,
                onPressed: () {},
              ),
              TapformButton(
                label: 'T',
                variant: TapformButtonVariant.text,
                onPressed: () {},
              ),
              TapformButton.icon(
                icon: const Icon(Icons.add),
                semanticLabel: 'Add',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
      // The text button and the icon button (text appearance by default).
      expect(find.byType(TextButton), findsNWidgets(2));
    });

    for (final brightness in Brightness.values) {
      testWidgets('colours come from the ColorScheme ($brightness)',
          (tester) async {
        await tester.pumpWidget(
          app(
            TapformButton(label: 'Go', onPressed: () {}),
            brightness: brightness,
          ),
        );
        final scheme = ThemeData(brightness: brightness).colorScheme;
        final material = materialOf(tester, find.byType(FilledButton));
        expect(material.color, scheme.primary);
        expect(material.textStyle!.color, scheme.onPrimary);
      });
    }

    testWidgets('size tokens set the visual height', (tester) async {
      Future<double> heightOf(TapformButtonSize size) async {
        await tester.pumpWidget(
          app(TapformButton(label: 'Go', size: size, onPressed: () {})),
        );
        return tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(FilledButton),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .height;
      }

      expect(await heightOf(TapformButtonSize.extraSmall), 32);
      expect(await heightOf(TapformButtonSize.small), 40);
      expect(await heightOf(TapformButtonSize.medium), 48);
      expect(await heightOf(TapformButtonSize.large), 56);
      expect(await heightOf(TapformButtonSize.extraLarge), 64);
    });

    testWidgets('extra-small buttons keep a 48dp tap target', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            size: TapformButtonSize.extraSmall,
            onPressed: () {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)).height, 48);
    });

    testWidgets('leading and trailing icons are laid out around the label',
        (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Next',
            leadingIcon: const Icon(Icons.arrow_back, key: Key('lead')),
            trailingIcon: const Icon(Icons.arrow_forward, key: Key('trail')),
            onPressed: () {},
          ),
        ),
      );
      final lead = tester.getCenter(find.byKey(const Key('lead'))).dx;
      final label = tester.getCenter(find.text('Next')).dx;
      final trail = tester.getCenter(find.byKey(const Key('trail'))).dx;
      expect(lead, lessThan(label));
      expect(label, lessThan(trail));
    });

    testWidgets('isFullWidth fills the available width', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 300,
            child: TapformButton(
              label: 'Go',
              isFullWidth: true,
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)).width, 300);
    });
  });

  group('style resolution', () {
    testWidgets('each layer overrides the one below, per property',
        (tester) async {
      const components = TapformComponentsTheme(
        button: TapformButtonThemeData(
          style: TapformButtonStyle(
            backgroundColor: red,
            borderRadius: 1,
            elevation: 1,
            minWidth: 101,
          ),
          sizes: {
            TapformButtonSize.medium: TapformButtonStyle(
              borderRadius: 2,
              elevation: 2,
              minWidth: 102,
            ),
          },
          variants: {
            TapformButtonVariant.primary: TapformButtonStyle(
              borderRadius: 3,
              elevation: 3,
            ),
          },
          customVariants: {
            'brand': TapformButtonStyle(elevation: 4),
          },
        ),
      );
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            customVariant: 'brand',
            style: const TapformButtonStyle(foregroundColor: green),
            onPressed: () {},
          ),
          components: components,
        ),
      );
      final material = materialOf(tester, find.byType(FilledButton));
      expect(material.color, red); // base
      expect(material.textStyle!.color, green); // widget
      expect(material.elevation, 4); // custom variant
      final shape = material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(3)); // variant
      expect(
        tester.getSize(find.byType(FilledButton)).width,
        greaterThanOrEqualTo(102),
      ); // size
    });

    testWidgets('a widget override replaces one property only', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            style: const TapformButtonStyle(backgroundColor: blue),
            onPressed: () {},
          ),
          components: const TapformComponentsTheme(
            button: TapformButtonThemeData(
              style: TapformButtonStyle(backgroundColor: red, borderRadius: 20),
            ),
          ),
        ),
      );
      final material = materialOf(tester, find.byType(FilledButton));
      expect(material.color, blue);
      expect(
        (material.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(20),
      );
    });

    testWidgets('disabled colours apply only when disabled', (tester) async {
      const style = TapformButtonStyle(
        backgroundColor: red,
        disabledBackgroundColor: green,
      );
      await tester.pumpWidget(
        app(const TapformButton(label: 'Go', style: style, onPressed: null)),
      );
      expect(materialOf(tester, find.byType(FilledButton)).color, green);
      await tester.pumpWidget(
        app(TapformButton(label: 'Go', style: style, onPressed: () {})),
      );
      await tester.pumpAndSettle();
      expect(materialOf(tester, find.byType(FilledButton)).color, red);
    });

    testWidgets('an unknown custom variant fails an assertion', (tester) async {
      await tester.pumpWidget(
        app(TapformButton(
            label: 'Go', customVariant: 'nope', onPressed: () {})),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets('a local Theme override applies to its subtree only',
        (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Column(
              children: [
                TapformButton(
                  key: const Key('outside'),
                  label: 'Outside',
                  onPressed: () {},
                ),
                Theme(
                  data: Theme.of(context).copyWith(
                    extensions: const [
                      TapformComponentsTheme(
                        button: TapformButtonThemeData(
                          style: TapformButtonStyle(backgroundColor: blue),
                        ),
                      ),
                    ],
                  ),
                  child: TapformButton(
                    key: const Key('inside'),
                    label: 'Inside',
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
          components: const TapformComponentsTheme(
            button: TapformButtonThemeData(
              style: TapformButtonStyle(backgroundColor: red),
            ),
          ),
        ),
      );
      Color? colorOf(String key) => materialOf(
            tester,
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byType(FilledButton),
            ),
          ).color;
      expect(colorOf('outside'), red);
      expect(colorOf('inside'), blue);
    });

    testWidgets('runtime theme changes update a mounted button',
        (tester) async {
      final completer = Completer<void>();
      var components = const TapformComponentsTheme(
        button: TapformButtonThemeData(
          style: TapformButtonStyle(backgroundColor: red),
        ),
      );
      late StateSetter setOuter;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            return app(
              TapformButton(label: 'Go', onPressed: () => completer.future),
              components: components,
            );
          },
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(indicator, findsOneWidget);

      setOuter(() {
        components = const TapformComponentsTheme(
          button: TapformButtonThemeData(
            style: TapformButtonStyle(backgroundColor: blue),
          ),
        );
      });
      // Let the theme animation and the button's colour animation finish
      // (the spinner never settles, so pump fixed intervals).
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(materialOf(tester, find.byType(FilledButton)).color, blue);
      // State (the running action) survived the theme change.
      expect(indicator, findsOneWidget);
      completer.complete();
      await tester.pumpAndSettle();
    });
  });

  group('disabled', () {
    testWidgets('null onPressed ignores taps and reports disabled',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(const TapformButton(label: 'Go', onPressed: null)),
      );
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        // containsSemantics is deprecated after 3.40, but its replacement
        // isSemantics does not exist on the supported 3.27 floor.
        // ignore: deprecated_member_use
        containsSemantics(
          label: 'Go',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      semantics.dispose();
    });
  });

  group('async actions', () {
    testWidgets('shows loading, ignores repeat presses, resets on success',
        (tester) async {
      var calls = 0;
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Save',
            onPressed: () {
              calls++;
              return completer.future;
            },
          ),
        ),
      );
      final sizeBefore = tester.getSize(find.byType(FilledButton));

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 1);
      expect(indicator, findsOneWidget);
      expect(tester.getSize(find.byType(FilledButton)), sizeBefore);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 1);

      completer.complete();
      await tester.pumpAndSettle();
      expect(indicator, findsNothing);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 2);
    });

    testWidgets('a synchronous callback shows no loading state',
        (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        app(TapformButton(label: 'Go', onPressed: () => calls++)),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 1);
      expect(indicator, findsNothing);
    });

    testWidgets('async errors go to onError and loading resets',
        (tester) async {
      Object? error;
      StackTrace? stack;
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Save',
            onPressed: () => completer.future,
            onError: (e, s) {
              error = e;
              stack = s;
            },
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      completer.completeError(StateError('boom'), StackTrace.current);
      await tester.pumpAndSettle();
      expect(error, isA<StateError>());
      expect(stack, isNotNull);
      expect(indicator, findsNothing);
    });

    testWidgets('synchronous throws go to onError', (tester) async {
      Object? error;
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            onPressed: () => throw ArgumentError('bad'),
            onError: (e, _) => error = e,
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(error, isA<ArgumentError>());
    });

    testWidgets('errors are reported to FlutterError without onError',
        (tester) async {
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(TapformButton(label: 'Save', onPressed: () => completer.future)),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      completer.completeError(StateError('boom'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isA<StateError>());
      expect(indicator, findsNothing);
    });

    testWidgets('removal mid-action is safe and still reports errors',
        (tester) async {
      Object? error;
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Save',
            onPressed: () => completer.future,
            onError: (e, _) => error = e,
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pumpWidget(app(const SizedBox()));
      completer.completeError(StateError('late'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(error, isA<StateError>());
    });

    testWidgets('controlled isLoading: true blocks presses', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        app(TapformButton(
            label: 'Go', isLoading: true, onPressed: () => calls++)),
      );
      expect(indicator, findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 0);
    });

    testWidgets('controlled isLoading: false still blocks a second press',
        (tester) async {
      var calls = 0;
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            isLoading: false,
            onPressed: () {
              calls++;
              return completer.future;
            },
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(indicator, findsNothing);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 1);
      completer.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('icon buttons show loading too', (tester) async {
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(
          TapformButton.icon(
            icon: const Icon(Icons.refresh),
            semanticLabel: 'Refresh',
            onPressed: () => completer.future,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(indicator, findsOneWidget);
      completer.complete();
      await tester.pumpAndSettle();
      expect(indicator, findsNothing);
    });
  });

  group('accessibility', () {
    testWidgets('Tab focuses, Enter and Space activate', (tester) async {
      var calls = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            focusNode: focusNode,
            onPressed: () => calls++,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(calls, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(calls, 2);
    });

    testWidgets('focus is kept while loading', (tester) async {
      final completer = Completer<void>();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            focusNode: focusNode,
            onPressed: () => completer.future,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(indicator, findsOneWidget);
      expect(focusNode.hasFocus, isTrue);
      completer.complete();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('loading is announced with the label', (tester) async {
      final semantics = tester.ensureSemantics();
      final completer = Completer<void>();
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Save',
            loadingSemanticLabel: 'Saving',
            onPressed: () => completer.future,
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        // containsSemantics is deprecated after 3.40, but its replacement
        // isSemantics does not exist on the supported 3.27 floor.
        // ignore: deprecated_member_use
        containsSemantics(label: 'Save', value: 'Saving', isButton: true),
      );
      completer.complete();
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        // containsSemantics is deprecated after 3.40, but its replacement
        // isSemantics does not exist on the supported 3.27 floor.
        // ignore: deprecated_member_use
        containsSemantics(label: 'Save', value: ''),
      );
      semantics.dispose();
    });

    testWidgets('icon-only buttons expose their semantic label',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          TapformButton.icon(
            icon: const Icon(Icons.delete),
            semanticLabel: 'Delete item',
            onPressed: () {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Delete item'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('semanticLabel replaces the visible label for readers',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'X',
            semanticLabel: 'Close dialog',
            onPressed: () {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Close dialog'), findsOneWidget);
      semantics.dispose();
    });
  });
}
