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

const _items = [
  TapformDropdownItem(value: 'pp', label: 'Phnom Penh'),
  TapformDropdownItem(value: 'sr', label: 'Siem Reap', subtitle: 'Temples'),
  TapformDropdownItem(value: 'kp', label: 'Kampot', enabled: false),
  TapformDropdownItem(value: 'bb', label: 'Battambang'),
];

void main() {
  testWidgets('renders across variants in light and dark', (tester) async {
    for (final brightness in Brightness.values) {
      for (final variant in [
        TapformTextFieldVariant.outlined,
        TapformTextFieldVariant.filled,
        TapformTextFieldVariant.glass,
        TapformTextFieldVariant.neumorphic,
        TapformTextFieldVariant.underline,
      ]) {
        await tester.pumpWidget(_form(
          TapformDropdownField<String>(
            variant: variant,
            label: 'Province',
            items: _items,
            initialValue: 'sr',
          ),
          brightness: brightness,
        ));
        expect(find.text('Siem Reap'), findsOneWidget);
        await tester.tap(find.byType(TapformDropdownField<String>));
        await tester.pumpAndSettle();
        expect(find.text('Battambang'), findsOneWidget, reason: '$variant');
        expect(tester.takeException(), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('opens, selects and closes', (tester) async {
    String? changed;
    await tester.pumpWidget(_form(TapformDropdownField<String>(
      label: 'Province',
      items: _items,
      onChanged: (value) => changed = value,
    )));
    expect(find.text('Battambang'), findsNothing);
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Battambang'), findsOneWidget);
    expect(find.text('Temples'), findsOneWidget);
    await tester.tap(find.text('Battambang'));
    await tester.pumpAndSettle();
    expect(changed, 'bb');
    expect(find.text('Battambang'), findsOneWidget);
    expect(find.text('Phnom Penh'), findsNothing);
  });

  testWidgets('a disabled option cannot be selected', (tester) async {
    String? changed;
    await tester.pumpWidget(_form(TapformDropdownField<String>(
      items: _items,
      onChanged: (value) => changed = value,
    )));
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kampot'));
    await tester.pumpAndSettle();
    expect(changed, isNull);
    expect(find.text('Phnom Penh'), findsOneWidget, reason: 'menu still open');
  });

  testWidgets('Escape and an outside tap close the menu', (tester) async {
    await tester.pumpWidget(_form(Column(
      children: [
        const TapformDropdownField<String>(items: _items),
        const SizedBox(height: 400),
        TextButton(onPressed: () {}, child: const Text('Outside')),
      ],
    )));
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh'), findsNothing);

    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh'), findsOneWidget);
    await tester.tap(find.text('Outside'));
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh'), findsNothing);
  });

  testWidgets('keyboard opens, navigates (skipping disabled) and selects',
      (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    String? changed;
    await tester.pumpWidget(_form(TapformDropdownField<String>(
      items: _items,
      focusNode: focusNode,
      onChanged: (value) => changed = value,
    )));
    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh'), findsOneWidget);
    // Highlight starts on Phnom Penh; down twice skips the disabled Kampot.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changed, 'bb');
    expect(focusNode.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changed, 'pp');

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changed, 'sr');
  });

  testWidgets('search filters by label', (tester) async {
    String? changed;
    await tester.pumpWidget(_form(TapformDropdownField<String>(
      items: _items,
      searchable: true,
      onChanged: (value) => changed = value,
    )));
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'REAP');
    await tester.pump();
    expect(find.text('Siem Reap'), findsOneWidget);
    expect(find.text('Phnom Penh'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changed, 'sr');

    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No options'), findsOneWidget);
  });

  testWidgets('multiple selection toggles and stays open', (tester) async {
    final formKey = GlobalKey<FormState>();
    final changes = <List<String>>[];
    List<String>? saved;
    await tester.pumpWidget(_form(
      TapformDropdownField<String>.multiple(
        items: _items,
        initialValues: const ['pp'],
        onSelectionChanged: changes.add,
        onSelectionSaved: (values) => saved = values,
        multiValidator: (values) =>
            values != null && values.length > 2 ? 'Too many' : null,
      ),
      formKey: formKey,
    ));
    expect(find.text('Phnom Penh'), findsOneWidget);
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_box), findsOneWidget);
    await tester.tap(find.text('Siem Reap'));
    await tester.pumpAndSettle();
    expect(changes.last, ['pp', 'sr']);
    expect(find.text('Phnom Penh, Siem Reap'), findsOneWidget);
    await tester.tap(find.text('Battambang'));
    await tester.pumpAndSettle();
    expect(formKey.currentState!.validate(), isFalse);
    await tester.tap(find.text('Phnom Penh').last);
    await tester.pumpAndSettle();
    expect(changes.last, ['sr', 'bb']);
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, ['sr', 'bb']);

    formKey.currentState!.reset();
    await tester.pump();
    expect(changes.last, ['pp']);
  });

  testWidgets('empty and loading states', (tester) async {
    await tester.pumpWidget(_form(const TapformDropdownField<String>(
      items: [],
    )));
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('No options'), findsOneWidget);

    await tester.pumpWidget(_form(TapformDropdownField<String>(
      key: UniqueKey(),
      items: const [],
      isLoading: true,
      variant: TapformTextFieldVariant.filled,
    )));
    await tester.pump();
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Loading…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
  });

  testWidgets('required validation, clear and reset', (tester) async {
    final formKey = GlobalKey<FormState>();
    String? changed = 'x';
    await tester.pumpWidget(_form(
      TapformDropdownField<String>(
        items: _items,
        isRequired: true,
        clearable: true,
        initialValue: 'pp',
        validator: (value) => value == 'bb' ? 'Not that one' : null,
        onChanged: (value) => changed = value,
      ),
      formKey: formKey,
    ));
    expect(formKey.currentState!.validate(), isTrue);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(changed, isNull);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);
    formKey.currentState!.reset();
    await tester.pump();
    expect(changed, 'pp');
  });

  testWidgets('disabled field does not open', (tester) async {
    await tester.pumpWidget(_form(const TapformDropdownField<String>(
      items: _items,
      enabled: false,
    )));
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh'), findsNothing);
  });

  testWidgets('announces the expanded state and option states', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_form(const TapformDropdownField<String>(
      label: 'Province',
      items: _items,
      initialValue: 'pp',
    )));
    final field = find.bySemanticsLabel('Province');
    expect(
      tester.getSemantics(field),
      // containsSemantics is deprecated on newer Flutter, but its
      // replacement does not exist on the 3.27 floor.
      // ignore: deprecated_member_use
      containsSemantics(
          isButton: true, hasExpandedState: true, isExpanded: false),
    );
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(field),
      // containsSemantics is deprecated on newer Flutter, but its
      // replacement does not exist on the 3.27 floor.
      // ignore: deprecated_member_use
      containsSemantics(hasExpandedState: true, isExpanded: true),
    );
    expect(
      tester.getSemantics(find.text('Kampot')),
      // containsSemantics is deprecated on newer Flutter, but its
      // replacement does not exist on the 3.27 floor.
      // ignore: deprecated_member_use
      containsSemantics(hasEnabledState: true, isEnabled: false),
    );
    expect(
      tester.getSemantics(find.text('Phnom Penh').last),
      // containsSemantics is deprecated on newer Flutter, but its
      // replacement does not exist on the 3.27 floor.
      // ignore: deprecated_member_use
      containsSemantics(isSelected: true),
    );
    handle.dispose();
  });

  testWidgets('custom item builder and selection text', (tester) async {
    await tester.pumpWidget(_form(TapformDropdownField<String>.multiple(
      items: _items,
      initialValues: const ['pp', 'sr'],
      selectionTextBuilder: (items) => '${items.length} selected',
      itemBuilder: (context, item, selected) =>
          Text('${item.label}${selected ? ' ✓' : ''}'),
    )));
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Phnom Penh ✓'), findsOneWidget);
    expect(find.text('Battambang'), findsOneWidget);
  });

  testWidgets('flips above the field when there is no room below',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Spacer(),
            TapformDropdownField<String>(items: _items),
          ],
        ),
      ),
    ));
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(InputDecorator).first);
    final option = tester.getRect(find.text('Battambang'));
    expect(option.bottom, lessThanOrEqualTo(field.top));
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
            body: TapformDropdownField<String>.multiple(
              label: 'ខេត្ត',
              items: _items,
              initialValues: ['pp', 'sr', 'bb'],
              clearable: true,
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(TapformDropdownField<String>));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
