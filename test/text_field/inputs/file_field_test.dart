import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../../helpers/app.dart';

const _pdf = TapformFile(name: 'invoice.pdf', size: 1258291);
const _jpg = TapformFile(name: 'photo.JPG', size: 2048);
const _exe = TapformFile(name: 'setup.exe', size: 100);
const _big = TapformFile(name: 'video.pdf', size: 20 * 1024 * 1024);

/// A fake picker that returns [result] and records each request.
class _FakePicker {
  _FakePicker([this.result]);

  List<TapformFile>? result;
  Object? error;
  Completer<List<TapformFile>?>? pending;
  final requests = <TapformFilePickRequest>[];

  Future<List<TapformFile>?> call(TapformFilePickRequest request) async {
    requests.add(request);
    final pending = this.pending;
    if (pending != null) return pending.future;
    final error = this.error;
    if (error != null) throw error;
    return result;
  }
}

Finder get _surface => find.byType(InkWell).first;

void main() {
  group('TapformFile', () {
    test('extension is lower-case without the dot', () {
      expect(_jpg.extension, 'jpg');
      expect(const TapformFile(name: 'README', size: 0).extension, '');
      expect(const TapformFile(name: '.env', size: 0).extension, '');
      expect(const TapformFile(name: 'a.tar.gz', size: 0).extension, 'gz');
    });

    test('formats sizes', () {
      expect(TapformFile.formatFileSize(512), '512 B');
      expect(TapformFile.formatFileSize(1024), '1 KB');
      expect(TapformFile.formatFileSize(1258291), '1.2 MB');
      expect(TapformFile.formatFileSize(150 * 1024 * 1024), '150 MB');
      expect(TapformFile.formatFileSize(3 * 1024 * 1024 * 1024), '3 GB');
    });

    test('equality', () {
      expect(
        const TapformFile(name: 'a.pdf', size: 1),
        const TapformFile(name: 'a.pdf', size: 1),
      );
      expect(
        const TapformFile(name: 'a.pdf', size: 1),
        isNot(const TapformFile(name: 'a.pdf', size: 2)),
      );
      expect(
        const TapformFilePickRequest(
          allowMultiple: true,
          allowedExtensions: ['pdf'],
        ),
        const TapformFilePickRequest(
          allowMultiple: true,
          allowedExtensions: ['pdf'],
        ),
      );
    });
  });

  testWidgets('shows the hint while empty', (tester) async {
    await tester.pumpWidget(app(TapformFileField(picker: _FakePicker().call)));
    expect(find.text('No file selected'), findsOneWidget);
    expect(find.byIcon(Icons.attach_file), findsOneWidget);
  });

  testWidgets('single pick replaces the file', (tester) async {
    final picker = _FakePicker([_pdf]);
    final changes = <List<TapformFile>>[];
    await tester.pumpWidget(
      app(TapformFileField(picker: picker.call, onChanged: changes.add)),
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.text('1.2 MB'), findsOneWidget);
    expect(picker.requests.single.allowMultiple, isFalse);

    picker.result = [_jpg, _pdf];
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('invoice.pdf'), findsNothing);
    expect(find.text('photo.JPG'), findsOneWidget);
    expect(changes, [
      [_pdf],
      [_jpg],
    ]);
    expect(() => changes.last.add(_pdf), throwsUnsupportedError);
  });

  testWidgets('multiple picks add files', (tester) async {
    final picker = _FakePicker([_pdf]);
    await tester.pumpWidget(
      app(TapformFileField(picker: picker.call, allowMultiple: true)),
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    picker.result = [_jpg];
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.text('photo.JPG'), findsOneWidget);
    expect(picker.requests.last.allowMultiple, isTrue);
  });

  testWidgets('rejects extensions case-insensitively', (tester) async {
    final picker = _FakePicker([_exe, _jpg]);
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: picker.call,
          allowMultiple: true,
          allowedExtensions: const ['.PDF', 'jpg'],
        ),
      ),
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(picker.requests.single.allowedExtensions, ['pdf', 'jpg']);
    expect(find.text('photo.JPG'), findsOneWidget);
    expect(find.text('setup.exe'), findsNothing);
    expect(find.text('setup.exe is not an allowed file type'), findsOneWidget);

    // The message stays until the next pick.
    picker.result = [_pdf];
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('setup.exe is not an allowed file type'), findsNothing);
  });

  testWidgets('rejects files that are too large', (tester) async {
    final picker = _FakePicker([_big]);
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: picker.call,
          maxFileSize: 5 * 1024 * 1024,
          fileTooLargeMessage: (file) => '${file.name}: max 5 MB',
        ),
      ),
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('video.pdf: max 5 MB'), findsOneWidget);
    expect(find.text('No file selected'), findsOneWidget);
  });

  testWidgets('limits the number of files', (tester) async {
    final picker = _FakePicker([
      _pdf,
      _jpg,
      const TapformFile(name: 'c.txt', size: 1),
    ]);
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: picker.call,
          allowMultiple: true,
          maxFiles: 2,
        ),
      ),
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.text('photo.JPG'), findsOneWidget);
    expect(find.text('c.txt'), findsNothing);
    expect(find.text('You can choose up to 2 files'), findsOneWidget);
  });

  testWidgets('removes a chip', (tester) async {
    final changes = <List<TapformFile>>[];
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: _FakePicker().call,
          allowMultiple: true,
          initialValue: const [_pdf, _jpg],
          onChanged: changes.add,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Remove invoice.pdf'));
    await tester.pumpAndSettle();
    expect(find.text('invoice.pdf'), findsNothing);
    expect(changes.single, [_jpg]);
  });

  testWidgets('not removable without remove buttons', (tester) async {
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: _FakePicker().call,
          removable: false,
          initialValue: const [_pdf],
        ),
      ),
    );
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('a picker that throws or cancels keeps the value', (
    tester,
  ) async {
    final picker = _FakePicker()..error = StateError('/secret/path');
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: picker.call,
          initialValue: const [_pdf],
          pickFailedMessage: 'Could not open files',
        ),
      ),
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.text('Could not open files'), findsOneWidget);
    expect(find.textContaining('secret'), findsNothing);

    picker.error = null;
    picker.result = null;
    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.text('Could not open files'), findsNothing);
  });

  testWidgets('shows progress and ignores taps while picking', (
    tester,
  ) async {
    final picker = _FakePicker()..pending = Completer();
    await tester.pumpWidget(app(TapformFileField(picker: picker.call)));
    await tester.tap(_surface);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(_surface);
    await tester.pump();
    expect(picker.requests, hasLength(1));
    picker.pending!.complete([_pdf]);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('invoice.pdf'), findsOneWidget);
  });

  testWidgets('a pick finishing after dispose is ignored', (tester) async {
    final picker = _FakePicker()..pending = Completer();
    await tester.pumpWidget(app(TapformFileField(picker: picker.call)));
    await tester.tap(_surface);
    await tester.pump();
    await tester.pumpWidget(app(const SizedBox()));
    picker.pending!.complete([_pdf]);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion shows a static progress icon', (tester) async {
    final picker = _FakePicker()..pending = Completer();
    await tester.pumpWidget(
      app(TapformFileField(picker: picker.call), disableAnimations: true),
    );
    await tester.tap(_surface);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
    picker.pending!.complete(null);
    await tester.pump();
  });

  testWidgets('keyboard: Enter opens the picker', (tester) async {
    final picker = _FakePicker([_pdf]);
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      app(TapformFileField(picker: picker.call, focusNode: focusNode)),
    );
    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(picker.requests, hasLength(1));
    expect(find.text('invoice.pdf'), findsOneWidget);
  });

  testWidgets('disabled does not open the picker', (tester) async {
    final picker = _FakePicker([_pdf]);
    await tester.pumpWidget(
      app(TapformFileField(picker: picker.call, enabled: false)),
    );
    await tester.tap(_surface, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(picker.requests, isEmpty);
  });

  testWidgets('validates, saves and resets in a form', (tester) async {
    final formKey = GlobalKey<FormState>();
    List<TapformFile>? saved;
    final changes = <List<TapformFile>>[];
    final picker = _FakePicker([_jpg]);
    await tester.pumpWidget(
      app(
        Form(
          key: formKey,
          child: TapformFileField(
            picker: picker.call,
            isRequired: true,
            label: 'Attachment',
            onSaved: (files) => saved = files,
            onChanged: changes.add,
            validator: (files) =>
                files!.any((f) => f.extension == 'jpg') ? null : 'Need a JPG',
          ),
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsOneWidget);

    await tester.tap(_surface);
    await tester.pumpAndSettle();
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, [_jpg]);

    formKey.currentState!.reset();
    await tester.pumpAndSettle();
    expect(find.text('photo.JPG'), findsNothing);
    expect(changes.last, isEmpty);
  });

  testWidgets('semantics: a button with the label and file names', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: _FakePicker().call,
          label: 'Attachment',
          initialValue: const [_pdf],
        ),
      ),
    );
    final node = tester.getSemantics(
      find.ancestor(of: _surface, matching: find.byType(Semantics)).first,
    );
    expect(node.label, contains('Attachment'));
    expect(node.value, 'invoice.pdf');
    expect(node.hint, 'Choose file');
    final remove = tester.getSemantics(find.byType(IconButton));
    expect('${remove.label} ${remove.tooltip}', contains('Remove invoice.pdf'));
    handle.dispose();
  });

  testWidgets('long names are truncated without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        TapformFileField(
          picker: _FakePicker().call,
          label: 'Attachment',
          initialValue: [
            TapformFile(name: '${'very-long-file-name-' * 8}.pdf', size: 10),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  for (final variant in TapformTextFieldVariant.values) {
    testWidgets('renders the ${variant.name} variant', (tester) async {
      await tester.pumpWidget(
        app(
          TapformFileField(
            picker: _FakePicker().call,
            variant: variant,
            label: 'File',
            initialValue: const [_pdf],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
