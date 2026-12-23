import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/field_chrome.dart';
import '../core/field_frame.dart';
import '../core/field_style_resolver.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';

/// A file chosen in a [TapformFileField].
///
/// The package does not read files itself: a [TapformFilePicker] supplied
/// by the app creates these, with whatever it has (a [path] on mobile and
/// desktop, [bytes] on the web).
///
/// Two files are equal when their [name], [size], [path] and [mimeType]
/// are equal and they hold the same [bytes] object (bytes are compared by
/// identity, not content).
@immutable
class TapformFile {
  /// Creates a file description.
  const TapformFile({
    required this.name,
    required this.size,
    this.path,
    this.bytes,
    this.mimeType,
  }) : assert(size >= 0, 'size must not be negative.');

  /// The file name, with its extension, for example `invoice.pdf`.
  final String name;

  /// The size in bytes.
  final int size;

  /// The path on the device, when the platform provides one.
  final String? path;

  /// The content, when the picker loaded it.
  final Uint8List? bytes;

  /// The MIME type, for example `application/pdf`, when known.
  final String? mimeType;

  /// The lower-case extension without the dot, for example `pdf`, or an
  /// empty string when the name has none.
  String get extension {
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  /// The size for display, for example `512 B`, `1.2 KB` or `3.4 MB`.
  String get formattedSize => formatFileSize(size);

  /// Formats a size in [bytes] for display, in powers of 1024: `512 B`,
  /// `1.2 KB`, `3 MB`, `1.5 GB`.
  static String formatFileSize(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    if (unit == 0) return '$bytes B';
    final rounded = value >= 100
        ? value.round().toString()
        : value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    return '$rounded ${units[unit]}';
  }

  @override
  bool operator ==(Object other) =>
      other is TapformFile &&
      other.name == name &&
      other.size == size &&
      other.path == path &&
      other.mimeType == mimeType &&
      identical(other.bytes, bytes);

  @override
  int get hashCode => Object.hash(name, size, path, mimeType, bytes);

  @override
  String toString() => 'TapformFile($name, $formattedSize)';
}

/// What a [TapformFileField] asks its [TapformFilePicker] for.
@immutable
class TapformFilePickRequest {
  /// Creates a request.
  const TapformFilePickRequest({
    required this.allowMultiple,
    this.allowedExtensions,
  });

  /// Whether the user may choose several files.
  final bool allowMultiple;

  /// The accepted extensions, lower-case and without dots, or `null` for
  /// any file. The field checks them again on the result, so a picker that
  /// cannot filter may ignore them.
  final List<String>? allowedExtensions;

  @override
  bool operator ==(Object other) =>
      other is TapformFilePickRequest &&
      other.allowMultiple == allowMultiple &&
      listEquals(other.allowedExtensions, allowedExtensions);

  @override
  int get hashCode => Object.hash(
        allowMultiple,
        allowedExtensions == null ? null : Object.hashAll(allowedExtensions!),
      );
}

/// Lets the user choose files, for a [TapformFileField].
///
/// Completes with the chosen files, or with `null` or an empty list when
/// the user cancels. The package has no platform dependency, so the app
/// supplies the picker; for example with the `file_picker` package:
///
/// ```dart
/// Future<List<TapformFile>?> pickFiles(TapformFilePickRequest request) async {
///   final result = await FilePicker.platform.pickFiles(
///     allowMultiple: request.allowMultiple,
///     type: request.allowedExtensions == null ? FileType.any : FileType.custom,
///     allowedExtensions: request.allowedExtensions,
///   );
///   return result?.files
///       .map((f) => TapformFile(name: f.name, size: f.size, path: f.path))
///       .toList();
/// }
/// ```
///
/// In tests, pass a function that returns fixed files.
typedef TapformFilePicker = Future<List<TapformFile>?> Function(
  TapformFilePickRequest request,
);

/// Builds the message for a rejected [file], for localisation.
typedef TapformFileMessageBuilder = String Function(TapformFile file);

/// A form field for choosing files through an app-supplied [picker].
///
/// Tapping the field (or pressing Enter or Space while it has focus)
/// opens the picker; while it is open the field shows a progress
/// indicator and ignores further taps. The chosen files appear as chips
/// with their name and size and, when [removable], a remove button.
///
/// Files that do not match [allowedExtensions] or are larger than
/// [maxFileSize], and files past [maxFiles], are not added; the message for
/// the first of them is shown as the field's error until the next pick or
/// removal. A picker that throws or is cancelled leaves the value as it
/// was; the error is not logged.
///
/// The value is an unmodifiable list. Use it inside a `Form` like any form
/// field: [validator], [onSaved], [isRequired] and `FormState.reset` (which
/// restores [initialValue] and calls [onChanged]) work as in
/// `TapformTextField`.
///
/// ```dart
/// TapformFileField(
///   label: 'Attachment',
///   picker: pickFiles,
///   allowedExtensions: const ['pdf', 'jpg'],
///   maxFileSize: 5 * 1024 * 1024,
///   onChanged: (files) => setState(() => attachments = files),
/// )
/// ```
class TapformFileField extends StatefulWidget {
  /// Creates a file field.
  const TapformFileField({
    super.key,
    required this.picker,
    this.initialValue = const [],
    this.onChanged,
    this.allowMultiple = false,
    this.allowedExtensions,
    this.maxFileSize,
    this.maxFiles,
    this.removable = true,
    this.invalidExtensionMessage,
    this.fileTooLargeMessage,
    this.tooManyFilesMessage,
    this.pickFailedMessage,
    this.hintText = 'No file selected',
    this.browseIcon,
    this.prefixIcon,
    this.browseSemanticLabel = 'Choose file',
    this.removeSemanticLabel = 'Remove',
    this.loadingSemanticLabel = 'Loading',
    this.variant,
    this.size,
    this.shape,
    this.style,
    this.motion,
    this.label,
    this.helperText,
    this.errorText,
    this.successText,
    this.warningText,
    this.labelPlacement,
    this.isRequired = false,
    this.requiredMessage = 'This field is required',
    this.requiredSemanticLabel = 'required',
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.width,
    this.isFullWidth = true,
    this.padding,
    this.semanticLabel,
    this.validator,
    this.autovalidateMode,
    this.onSaved,
  })  : assert(maxFileSize == null || maxFileSize > 0,
            'maxFileSize must be greater than 0.'),
        assert(maxFiles == null || maxFiles > 0,
            'maxFiles must be greater than 0.');

  /// Lets the user choose files. Required: see [TapformFilePicker].
  final TapformFilePicker picker;

  /// The initial files, restored by `FormState.reset`.
  final List<TapformFile> initialValue;

  /// Called with the new files after a pick, a removal or a form reset.
  final ValueChanged<List<TapformFile>>? onChanged;

  /// Whether the user may choose several files. When false a new pick
  /// replaces the file.
  final bool allowMultiple;

  /// The accepted extensions, without dots and in any case, for example
  /// `['pdf', 'PNG']`; `null` accepts any file.
  final List<String>? allowedExtensions;

  /// The largest accepted file, in bytes; `null` for no limit.
  final int? maxFileSize;

  /// The most files the field holds when [allowMultiple]; `null` for no
  /// limit.
  final int? maxFiles;

  /// Whether chips have a remove button.
  final bool removable;

  /// The message for a file with an extension that is not allowed.
  /// Defaults to `'<name> is not an allowed file type'`.
  final TapformFileMessageBuilder? invalidExtensionMessage;

  /// The message for a file larger than [maxFileSize]. Defaults to
  /// `'<name> is larger than <maxFileSize>'`.
  final TapformFileMessageBuilder? fileTooLargeMessage;

  /// The message when more than [maxFiles] files are chosen. Defaults to
  /// `'You can choose up to <maxFiles> files'`.
  final String Function(int maxFiles)? tooManyFilesMessage;

  /// The message when the picker throws; `null` shows nothing.
  final String? pickFailedMessage;

  /// The text shown while no file is chosen.
  final String hintText;

  /// Replaces the default attachment icon at the end of the field.
  final Widget? browseIcon;

  /// An icon at the start of the field.
  final Widget? prefixIcon;

  /// How screen readers describe what tapping the field does.
  final String browseSemanticLabel;

  /// The tooltip and screen-reader label of a chip's remove button,
  /// followed by the file name.
  final String removeSemanticLabel;

  /// How screen readers read the progress indicator while picking.
  final String loadingSemanticLabel;

  /// The appearance. Defaults to the theme's variant, then outlined.
  final TapformTextFieldVariant? variant;

  /// The size. Defaults to the theme's size, then medium.
  final TapformTextFieldSize? size;

  /// The geometry.
  final TapformTextFieldShape? shape;

  /// Style overrides, over the theme.
  final TapformTextFieldStyle? style;

  /// Motion overrides.
  final TapformTextFieldMotion? motion;

  /// The label.
  final String? label;

  /// Helper text under the field.
  final String? helperText;

  /// An error shown under the field; it wins over rejection messages and
  /// the validator's error.
  final String? errorText;

  /// A success message under the field.
  final String? successText;

  /// A warning under the field.
  final String? warningText;

  /// Where the label goes. Defaults to inside, or above for the minimal
  /// variant.
  final TapformLabelPlacement? labelPlacement;

  /// Whether choosing no file is invalid. Adds a required marker to
  /// [label] and fails validation with [requiredMessage].
  final bool isRequired;

  /// The error when [isRequired] and no file is chosen.
  final String requiredMessage;

  /// How screen readers read the required marker.
  final String requiredSemanticLabel;

  /// Whether the field can be used.
  final bool enabled;

  /// The focus node of the field. Owned by the caller and never disposed by
  /// the field; when `null` the field owns one.
  final FocusNode? focusNode;

  /// Whether the field takes focus when first built.
  final bool autofocus;

  /// A fixed width.
  final double? width;

  /// Whether the field fills the available width.
  final bool isFullWidth;

  /// Padding around the whole field.
  final EdgeInsetsGeometry? padding;

  /// The screen-reader label. Defaults to [label].
  final String? semanticLabel;

  /// Validates the files, after the required check.
  final FormFieldValidator<List<TapformFile>>? validator;

  /// When the field validates itself.
  final AutovalidateMode? autovalidateMode;

  /// Called with the files by `FormState.save`.
  final FormFieldSetter<List<TapformFile>>? onSaved;

  @override
  State<TapformFileField> createState() => _TapformFileFieldState();
}

class _FileFormField extends FormField<List<TapformFile>> {
  const _FileFormField({
    super.key,
    required super.builder,
    super.validator,
    super.onSaved,
    super.initialValue,
    super.enabled,
    super.autovalidateMode,
    super.forceErrorText,
    required this.onResetting,
    required this.onAfterReset,
    required this.onValidated,
  });

  final VoidCallback onResetting;
  final VoidCallback onAfterReset;
  final ValueChanged<bool> onValidated;

  @override
  FormFieldState<List<TapformFile>> createState() => _FileFormFieldState();
}

class _FileFormFieldState extends FormFieldState<List<TapformFile>> {
  _FileFormField get _field => widget as _FileFormField;

  @override
  void reset() {
    _field.onResetting();
    super.reset();
    _field.onAfterReset();
  }

  @override
  bool validate() {
    final valid = super.validate();
    _field.onValidated(valid);
    return valid;
  }
}

class _TapformFileFieldState extends State<TapformFileField> {
  final GlobalKey<_FileFormFieldState> _fieldKey = GlobalKey();
  final GlobalKey<FieldShakerState> _shakerKey = GlobalKey();
  FocusNode? _ownedFocusNode;
  bool _focused = false;
  bool _hovered = false;
  bool _picking = false;
  String? _rejection;
  ResolvedFieldMotion? _motion;

  FocusNode get _focusNode => widget.focusNode ?? _ownedFocusNode!;

  List<TapformFile> get _files =>
      _fieldKey.currentState?.value ?? widget.initialValue;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _ownedFocusNode = _createFocusNode();
    _focusNode.addListener(_handleFocusChanged);
    _focused = _focusNode.hasFocus;
  }

  FocusNode _createFocusNode() => FocusNode(debugLabel: 'TapformFileField');

  @override
  void didUpdateWidget(TapformFileField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)
          ?.removeListener(_handleFocusChanged);
      if (widget.focusNode == null) {
        _ownedFocusNode = _createFocusNode();
      } else {
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
      }
      _focusNode.addListener(_handleFocusChanged);
      _focused = _focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    final focused = _focusNode.hasFocus;
    if (focused != _focused) setState(() => _focused = focused);
  }

  List<String>? get _allowedExtensions => widget.allowedExtensions
      ?.map((e) => e.toLowerCase().replaceFirst(RegExp(r'^\.'), ''))
      .toList(growable: false);

  Future<void> _pick() async {
    if (_picking || !widget.enabled) return;
    setState(() => _picking = true);
    final allowed = _allowedExtensions;
    List<TapformFile>? picked;
    var failed = false;
    try {
      picked = await widget.picker(
        TapformFilePickRequest(
          allowMultiple: widget.allowMultiple,
          allowedExtensions: allowed,
        ),
      );
    } catch (_) {
      // Not reported: the error may contain file names or paths.
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _picking = false;
      _rejection = failed ? widget.pickFailedMessage : null;
    });
    if (failed || picked == null || picked.isEmpty) return;

    final accepted = <TapformFile>[];
    String? rejection;
    for (final file in picked) {
      if (allowed != null && !allowed.contains(file.extension)) {
        rejection ??= widget.invalidExtensionMessage?.call(file) ??
            '${file.name} is not an allowed file type';
        continue;
      }
      final maxSize = widget.maxFileSize;
      if (maxSize != null && file.size > maxSize) {
        rejection ??= widget.fileTooLargeMessage?.call(file) ??
            '${file.name} is larger than '
                '${TapformFile.formatFileSize(maxSize)}';
        continue;
      }
      accepted.add(file);
    }
    final current = _files;
    var next = current;
    if (!widget.allowMultiple) {
      if (accepted.isNotEmpty) next = [accepted.first];
    } else if (accepted.isNotEmpty) {
      final combined = [...current, ...accepted];
      final max = widget.maxFiles;
      if (max != null && combined.length > max) {
        rejection ??= widget.tooManyFilesMessage?.call(max) ??
            'You can choose up to $max files';
        next = combined.sublist(0, max);
      } else {
        next = combined;
      }
    }
    setState(() => _rejection = rejection);
    if (!identical(next, current)) _setFiles(next);
  }

  void _setFiles(List<TapformFile> files) {
    final value = List<TapformFile>.unmodifiable(files);
    _fieldKey.currentState?.didChange(value);
    widget.onChanged?.call(value);
  }

  void _remove(TapformFile file) {
    final files = [..._files]..remove(file);
    setState(() => _rejection = null);
    _setFiles(files);
  }

  void _handleReset() => _rejection = null;

  void _handleAfterReset() {
    setState(() {});
    widget.onChanged?.call(_files);
  }

  void _handleValidated(bool valid) {
    if (valid) return;
    final motion = _motion;
    _shakerKey.currentState?.shake(
      enabled: motion?.errorShake ?? false,
      haptic: motion?.haptics ?? false,
    );
  }

  String? _combinedValidator(List<TapformFile>? value) {
    final files = value ?? const <TapformFile>[];
    if (widget.isRequired && files.isEmpty) return widget.requiredMessage;
    return widget.validator?.call(files);
  }

  @override
  Widget build(BuildContext context) {
    return _FileFormField(
      key: _fieldKey,
      initialValue: List<TapformFile>.unmodifiable(widget.initialValue),
      validator: _combinedValidator,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      onResetting: _handleReset,
      onAfterReset: _handleAfterReset,
      onValidated: _handleValidated,
      builder: (field) => _buildField(context, field),
    );
  }

  Widget _buildField(
    BuildContext context,
    FormFieldState<List<TapformFile>> field,
  ) {
    final files = field.value ?? const <TapformFile>[];
    final error = widget.errorText ?? _rejection ?? field.errorText;
    final frame = FieldFrame.resolve(
      context,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape,
      style: widget.style,
      motion: widget.motion,
      labelPlacement: widget.labelPlacement,
      enabled: widget.enabled,
      loading: _picking,
      focused: _focused,
      hovered: _hovered,
      filled: files.isNotEmpty,
      errorText: error,
      warningText: widget.warningText,
      successText: widget.successText,
      helperText: widget.helperText,
    );
    _motion = frame.motion;
    final style = frame.style;

    final suffix = _picking
        ? Semantics(
            label: widget.loadingSemanticLabel,
            child: fieldProgress(style, animate: frame.motion.animate),
          )
        : ExcludeSemantics(
            child: SizedBox.square(
              dimension: iconBoxOf(style),
              child: Center(
                child: frame.sizedIcon(
                  widget.browseIcon ?? const Icon(Icons.attach_file),
                ),
              ),
            ),
          );
    final canRemove = widget.removable && widget.enabled && !_picking;
    final decorator = InputDecorator(
      decoration: frame.decoration(
        label: widget.label,
        isRequired: widget.isRequired,
        requiredSemanticLabel: widget.requiredSemanticLabel,
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: suffix,
      ),
      isEmpty: files.isEmpty,
      isFocused: _focused,
      isHovering: _hovered,
      textAlignVertical: TextAlignVertical.center,
      child: files.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final file in files)
                    _FileChip(
                      file: file,
                      style: style,
                      removeLabel: widget.removeSemanticLabel,
                      onRemove: canRemove ? () => _remove(file) : null,
                    ),
                ],
              ),
            ),
    );
    const clear = Color(0x00000000);
    final input = Semantics(
      container: true,
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel ?? widget.label,
      value: files.isEmpty
          ? widget.hintText
          : files.map((file) => file.name).join(', '),
      hint: widget.browseSemanticLabel,
      child: InkWell(
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        canRequestFocus: widget.enabled,
        onTap: widget.enabled ? _pick : null,
        onHover: (hovered) {
          if (hovered != _hovered) setState(() => _hovered = hovered);
        },
        customBorder: style.shape,
        focusColor: clear,
        hoverColor: clear,
        highlightColor: clear,
        child: decorator,
      ),
    );

    return frame.chrome(
      input: input,
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      shakerKey: _shakerKey,
      animateSize: true,
      width: widget.width,
      isFullWidth: widget.isFullWidth,
      padding: widget.padding,
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({
    required this.file,
    required this.style,
    required this.removeLabel,
    required this.onRemove,
  });

  final TapformFile file;
  final ResolvedFieldStyle style;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onSecondaryContainer;
    final text = style.helperStyle.copyWith(color: foreground);
    final onRemove = this.onRemove;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: EdgeInsetsDirectional.only(
        start: 8,
        end: onRemove == null ? 10 : 0,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_outlined, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: ExcludeSemantics(
              child: Text(
                file.name,
                style: text.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 6),
          ExcludeSemantics(
            child: Text(
              file.formattedSize,
              style: text.copyWith(color: foreground.withValues(alpha: 0.72)),
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: '$removeLabel ${file.name}',
              onPressed: onRemove,
              icon: const Icon(Icons.close),
              iconSize: 16,
              color: foreground,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }
}
