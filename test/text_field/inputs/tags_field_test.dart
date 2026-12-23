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

Finder get _input => find.byType(TextField);

@immutable
class _Skill {
  const _Skill(this.name);

  final String name;

  @override
  bool operator ==(Object other) =>
      other is _Skill && other.name.toLowerCase() == name.toLowerCase();

  @override
  int get hashCode => name.toLowerCase().hashCode;
}

void main() {
  testWidgets('renders across variants in light and dark', (tester) async {
    for (final brightness in Brightness.values) {
      for (final variant in [
        TapformTextFieldVariant.outlined,
        TapformTextFieldVariant.filled,
        TapformTextFieldVariant.glass,
        TapformTextFieldVariant.neumorphic,
        TapformTextFieldVariant.minimal,
      ]) {
        await tester.pumpWidget(_form(
          TapformTagsField<String>(
            variant: variant,
            label: 'Skills',
            initialValue: const ['Dart', 'Flutter'],
          ),
          brightness: brightness,
        ));
        expect(find.byType(InputChip), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('adds tags with separators and Enter', (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_form(TapformTagsField<String>(
      onChanged: changes.add,
    )));
    await tester.enterText(_input, 'dart,');
    await tester.pump();
    expect(find.widgetWithText(InputChip, 'dart'), findsOneWidget);
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);

    await tester.enterText(_input, ' flutter , firebase,ui');
    await tester.pump();
    expect(changes.last, ['dart', 'flutter', 'firebase']);
    expect(tester.widget<TextField>(_input).controller!.text, 'ui');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(changes.last, ['dart', 'flutter', 'firebase', 'ui']);

    await tester.enterText(_input, 'line\n');
    await tester.pump();
    expect(changes.last.last, 'line');

    await tester.enterText(_input, '   ,');
    await tester.pump();
    expect(changes.last.length, 5, reason: 'empty text is ignored');
  });

  testWidgets('removes tags with the delete button and Backspace',
      (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_form(TapformTagsField<String>(
      initialValue: const ['a', 'b', 'c'],
      onChanged: changes.add,
    )));
    await tester.tap(find.byTooltip('Remove b'));
    await tester.pump();
    expect(changes.last, ['a', 'c']);

    await tester.tap(_input);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(changes.last, ['a']);

    await tester.enterText(_input, 'x');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(changes.last, ['a'], reason: 'Backspace edits non-empty text');
  });

  testWidgets('prevents duplicates and reports them', (tester) async {
    final duplicates = <String>[];
    final changes = <List<String>>[];
    await tester.pumpWidget(_form(TapformTagsField<String>(
      initialValue: const ['dart'],
      onChanged: changes.add,
      onDuplicate: duplicates.add,
    )));
    await tester.enterText(_input, 'dart,');
    await tester.pump();
    expect(duplicates, ['dart']);
    expect(changes, isEmpty);
    expect(find.byType(InputChip), findsOneWidget);
  });

  testWidgets('allows duplicates when asked', (tester) async {
    await tester.pumpWidget(_form(const TapformTagsField<String>(
      initialValue: ['dart'],
      allowDuplicates: true,
    )));
    await tester.enterText(_input, 'dart,');
    await tester.pump();
    expect(find.byType(InputChip), findsNWidgets(2));
  });

  testWidgets('stops at maxTags with a warning', (tester) async {
    await tester.pumpWidget(_form(const TapformTagsField<String>(
      initialValue: ['a'],
      maxTags: 2,
    )));
    await tester.enterText(_input, 'b,c,');
    await tester.pump();
    expect(find.byType(InputChip), findsNWidgets(2));
    expect(find.text('Maximum number of tags reached'), findsOneWidget);
    expect(tester.widget<TextField>(_input).readOnly, isTrue);
  });

  testWidgets('custom tag types use tagFromText and tagLabel', (tester) async {
    final changes = <List<_Skill>>[];
    await tester.pumpWidget(_form(TapformTagsField<_Skill>(
      tagFromText: (text) => text.length < 2 ? null : _Skill(text),
      tagLabel: (skill) => '#${skill.name}',
      onChanged: changes.add,
    )));
    await tester.enterText(_input, 'Go,x,');
    await tester.pump();
    expect(changes.single, const [_Skill('go')]);
    expect(find.text('#Go'), findsOneWidget);
    await tester.enterText(_input, 'GO,');
    await tester.pump();
    expect(changes.length, 1, reason: 'equal by ==');
  });

  testWidgets('suggestions filter, navigate and add', (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_form(TapformTagsField<String>(
      initialValue: const ['Dart'],
      suggestions: const ['Dart', 'Flutter', 'Firebase', 'Figma'],
      onChanged: changes.add,
    )));
    await tester.enterText(_input, 'f');
    await tester.pump();
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Figma'), findsOneWidget);
    await tester.enterText(_input, 'fi');
    await tester.pump();
    expect(find.text('Flutter'), findsNothing);
    await tester.tap(find.text('Figma'));
    await tester.pump();
    expect(changes.last, ['Dart', 'Figma']);

    await tester.enterText(_input, 'fi');
    await tester.pump();
    expect(find.text('Figma'), findsOneWidget, reason: 'chip only');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(changes.last, ['Dart', 'Figma', 'Firebase']);

    await tester.enterText(_input, 'fl');
    await tester.pump();
    expect(find.text('Flutter'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Flutter'), findsNothing);
  });

  testWidgets('validates, saves and resets in a Form', (tester) async {
    final formKey = GlobalKey<FormState>();
    List<String>? saved;
    final changes = <List<String>>[];
    await tester.pumpWidget(_form(
      TapformTagsField<String>(
        isRequired: true,
        onChanged: changes.add,
        onSaved: (value) => saved = value,
        validator: (tags) =>
            tags != null && tags.length > 2 ? 'Too many' : null,
      ),
      formKey: formKey,
    ));
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);
    await tester.enterText(_input, 'a,b,');
    await tester.pump();
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, ['a', 'b']);
    await tester.enterText(_input, 'c,');
    expect(formKey.currentState!.validate(), isFalse);
    formKey.currentState!.reset();
    await tester.pump();
    expect(changes.last, isEmpty);
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets('commits text when focus leaves', (tester) async {
    final other = FocusNode();
    addTearDown(other.dispose);
    final changes = <List<String>>[];
    await tester.pumpWidget(_form(Column(
      children: [
        TapformTagsField<String>(onChanged: changes.add),
        Focus(focusNode: other, child: const SizedBox(height: 10)),
      ],
    )));
    await tester.enterText(_input, 'pending');
    other.requestFocus();
    await tester.pump();
    expect(changes.last, ['pending']);
  });

  testWidgets('disabled field blocks editing and removing', (tester) async {
    await tester.pumpWidget(_form(const TapformTagsField<String>(
      enabled: false,
      initialValue: ['a'],
    )));
    expect(tester.widget<TextField>(_input).enabled, isFalse);
    expect(tester.widget<InputChip>(find.byType(InputChip)).onDeleted, isNull);
  });

  testWidgets('tapping the surface focuses the input', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(_form(TapformTagsField<String>(
      focusNode: focusNode,
      label: 'Tags',
      initialValue: const ['a'],
    )));
    await tester.tapAt(tester.getTopRight(find.byType(InputDecorator).first) +
        const Offset(-40, 20));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('custom chip builder', (tester) async {
    await tester.pumpWidget(_form(TapformTagsField<String>(
      initialValue: const ['a', 'b'],
      chipBuilder: (context, tag, onDeleted) =>
          TextButton(onPressed: onDeleted, child: Text('[$tag]')),
    )));
    await tester.tap(find.text('[a]'));
    await tester.pump();
    expect(find.text('[a]'), findsNothing);
    expect(find.text('[b]'), findsOneWidget);
  });

  testWidgets('RTL and large text wrap at 320 px without overflow',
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
            body: TapformTagsField<String>(
              label: 'ស្លាក',
              initialValue: ['ភ្នំពេញ', 'សៀមរាប', 'បាត់ដំបង', 'កំពត'],
              helperText: 'Separate tags with commas',
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    final chips = tester.getRect(find.byType(InputChip).first);
    final last = tester.getRect(find.byType(InputChip).last);
    expect(last.top, greaterThan(chips.top), reason: 'chips wrap');
  });
}
