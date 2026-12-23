import 'dart:typed_data';

import 'package:tapform_widget_components/tapform_widget_components.dart';

/// A stand-in for a real file picker, so the gallery runs without
/// platform plugins.
///
/// In an app, adapt a picker package instead, for example with
/// `file_picker`:
///
/// ```dart
/// Future<List<TapformFile>?> pick(TapformFilePickRequest request) async {
///   final result = await FilePicker.platform.pickFiles(
///     allowMultiple: request.allowMultiple,
///     type: request.allowedExtensions == null ? FileType.any : FileType.custom,
///     allowedExtensions: request.allowedExtensions,
///     withData: true,
///   );
///   return result?.files
///       .map((f) => TapformFile(name: f.name, size: f.size, bytes: f.bytes))
///       .toList();
/// }
/// ```
Future<List<TapformFile>?> fakeFilePicker(
  TapformFilePickRequest request,
) async {
  await Future<void>.delayed(const Duration(milliseconds: 400));
  final files = [
    TapformFile(
      name: 'product-photo.jpg',
      size: 1250000,
      mimeType: 'image/jpeg',
      bytes: Uint8List(0),
    ),
    const TapformFile(name: 'spec-sheet.pdf', size: 320000),
    const TapformFile(name: 'raw-footage.mov', size: 48000000),
  ];
  return request.allowMultiple ? files : files.take(1).toList();
}
