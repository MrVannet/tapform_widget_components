import 'dart:async';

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

const _fruits = ['Apple', 'Apricot', 'Banana', 'Blueberry', 'Cherry'];

Iterable<String> _local(String query) =>
    _fruits.where((f) => f.toLowerCase().startsWith(query.toLowerCase()));

void main() {
  testWidgets('renders across variants in light and dark', (tester) async {
    for (final brightness in Brightness.values) {
      for (final variant in [
        TapformTextFieldVariant.outlined,
        TapformTextFieldVariant.filled,
        TapformTextFieldVariant.glass,
        TapformTextFieldVariant.neumorphic,
      ]) {
        await tester.pumpWidget(_form(
          TapformAutocompleteField<String>(
            key: ValueKey('$brightness$variant'),
            variant: variant,
            label: 'Fruit',
            debounceDuration: Duration.zero,
            suggestionsBuilder: _local,
          ),
          brightness: brightness,
        ));
        await tester.enterText(find.byType(TextField), 'ap');
        await tester.pump();
        expect(find.text('Apricot'), findsOneWidget, reason: '$variant');
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('local suggestions and tap selection', (tester) async {
    String? selected;
    final changes = <String>[];
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      debounceDuration: Duration.zero,
      suggestionsBuilder: _local,
      onSelected: (value) => selected = value,
      onChanged: changes.add,
    )));
    await tester.enterText(find.byType(TextField), 'b');
    await tester.pump();
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Blueberry'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    await tester.tap(find.text('Blueberry'));
    await tester.pump();
    expect(selected, 'Blueberry');
    expect(changes, ['b']);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Blueberry');
    expect(find.text('Banana'), findsNothing);
  });

  testWidgets('menu sits under the text surface, not under helper text',
      (tester) async {
    await tester.pumpWidget(_form(const TapformAutocompleteField<String>(
      label: 'Fruit',
      labelPlacement: TapformLabelPlacement.above,
      helperText: 'Pick one',
      debounceDuration: Duration.zero,
      suggestionsBuilder: _local,
    )));
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump();
    final surface = tester.getRect(find.byType(InputDecorator));
    final option = tester.getRect(find.text('Apple'));
    final helper = tester.getRect(find.text('Pick one'));
    expect(option.top, greaterThan(surface.bottom));
    expect(option.top, lessThan(helper.bottom + 8));
  });

  testWidgets('debounces asynchronous suggestions', (tester) async {
    final queries = <String>[];
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      suggestionsBuilder: (query) async {
        queries.add(query);
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return _local(query);
      },
    )));
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'ap');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'apr');
    await tester.pump(const Duration(milliseconds: 299));
    expect(queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(queries, ['apr']);
    expect(find.text('Loading…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Loading…'), findsNothing);
    expect(find.text('Apricot'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('a stale response never replaces newer results', (tester) async {
    final pending = <String, Completer<Iterable<String>>>{};
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      debounceDuration: Duration.zero,
      suggestionsBuilder: (query) =>
          (pending[query] = Completer<Iterable<String>>()).future,
    )));
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'b');
    await tester.pump();
    pending['b']!.complete(const ['Banana']);
    await tester.pump();
    expect(find.text('Banana'), findsOneWidget);
    pending['a']!.complete(const ['Apple']);
    await tester.pump();
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Banana'), findsOneWidget);
  });

  testWidgets('shows the error and empty states', (tester) async {
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      debounceDuration: Duration.zero,
      suggestionsBuilder: (query) async {
        if (query == 'x') throw StateError('secret $query');
        return const <String>[];
      },
    )));
    await tester.enterText(find.byType(TextField), 'x');
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not load suggestions'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'y');
    await tester.pump();
    await tester.pump();
    expect(find.text('No suggestions'), findsOneWidget);
  });

  testWidgets('a synchronous throw is handled', (tester) async {
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      debounceDuration: Duration.zero,
      suggestionsBuilder: (query) => throw StateError('boom'),
    )));
    await tester.enterText(find.byType(TextField), 'x');
    await tester.pump();
    expect(find.text('Could not load suggestions'), findsOneWidget);
  });

  testWidgets('keyboard navigation selects and Escape closes', (tester) async {
    String? selected;
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      debounceDuration: Duration.zero,
      suggestionsBuilder: _local,
      onSelected: (value) => selected = value,
    )));
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(selected, 'Apricot');

    await tester.enterText(find.byType(TextField), 'b');
    await tester.pump();
    expect(find.text('Banana'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(selected, 'Blueberry');

    await tester.enterText(find.byType(TextField), 'c');
    await tester.pump();
    expect(find.text('Cherry'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Cherry'), findsNothing);
  });

  testWidgets('respects minQueryLength and custom display strings',
      (tester) async {
    final queries = <String>[];
    await tester.pumpWidget(_form(TapformAutocompleteField<int>(
      debounceDuration: Duration.zero,
      minQueryLength: 2,
      displayStringForOption: (value) => 'Item $value',
      suggestionsBuilder: (query) {
        queries.add(query);
        return const [1, 2];
      },
    )));
    await tester.enterText(find.byType(TextField), 'i');
    await tester.pump();
    expect(queries, isEmpty);
    await tester.enterText(find.byType(TextField), 'it');
    await tester.pump();
    expect(find.text('Item 2'), findsOneWidget);
  });

  testWidgets('validates and saves in a Form', (tester) async {
    final formKey = GlobalKey<FormState>();
    String? saved;
    await tester.pumpWidget(_form(
      TapformAutocompleteField<String>(
        isRequired: true,
        suggestionsBuilder: _local,
        onSaved: (value) => saved = value,
      ),
      formKey: formKey,
    ));
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kiwi');
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, 'Kiwi');
    await tester.pumpAndSettle();
  });

  testWidgets('disabled field does not query', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      enabled: false,
      debounceDuration: Duration.zero,
      suggestionsBuilder: (query) {
        calls++;
        return _fruits;
      },
    )));
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();
    expect(calls, 0);
  });

  testWidgets('pending timers and requests are dropped on dispose',
      (tester) async {
    final completer = Completer<Iterable<String>>();
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      suggestionsBuilder: (query) => completer.future,
    )));
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    completer.complete(const ['Apple']);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps a caller controller and focus node', (tester) async {
    final controller = TextEditingController(text: 'Ch');
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(_form(TapformAutocompleteField<String>(
      controller: controller,
      focusNode: focusNode,
      debounceDuration: Duration.zero,
      suggestionsBuilder: _local,
    )));
    expect(find.text('Ch'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Che');
    await tester.pump();
    await tester.tap(find.text('Cherry'));
    await tester.pump();
    expect(controller.text, 'Cherry');
    expect(focusNode.hasFocus, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(controller.text, 'Cherry');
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
            body: TapformAutocompleteField<String>(
              label: 'ផ្លែឈើ',
              debounceDuration: Duration.zero,
              suggestionsBuilder: _local,
            ),
          ),
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'b');
    await tester.pump();
    expect(find.text('Banana'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
