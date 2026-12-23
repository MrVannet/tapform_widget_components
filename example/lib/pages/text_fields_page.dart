import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import 'code_block.dart';
import 'forms/fake_file_picker.dart';
import 'section.dart';

/// The message shown below the playground field.
enum _Message { none, helper, error, warning, success }

/// The text field gallery: an interactive playground with generated code,
/// then every variant, input type, state and size.
class TextFieldsPage extends StatefulWidget {
  /// Creates the text fields page.
  const TextFieldsPage({super.key});

  @override
  State<TextFieldsPage> createState() => _TextFieldsPageState();
}

class _TextFieldsPageState extends State<TextFieldsPage> {
  TapformTextFieldType _type = TapformTextFieldType.text;
  TapformTextFieldVariant _variant = TapformTextFieldVariant.outlined;
  TapformTextFieldSize _size = TapformTextFieldSize.medium;
  TapformTextFieldShape? _shape;
  TapformLabelPlacement _placement = TapformLabelPlacement.inside;
  _Message _message = _Message.helper;
  bool _required = false;
  bool _clear = true;
  bool _counter = false;
  bool _loading = false;
  bool _enabled = true;
  bool _readOnly = false;
  bool _dense = false;
  bool _prefixIcon = false;
  bool _animate = true;
  bool _glow = false;
  bool _shake = true;
  bool _backdrop = false;
  int _quantity = 1;

  /// Bumped to rebuild the preview from scratch (its text and focus).
  int _previewKey = 0;

  static String _enumName(Enum value) => value.name;

  String? get _helper => _message == _Message.helper ? 'Helper text' : null;
  String? get _error =>
      _message == _Message.error ? 'Something is not right' : null;
  String? get _warning =>
      _message == _Message.warning ? 'Double-check this value' : null;
  String? get _success => _message == _Message.success ? 'Looks good' : null;

  Widget _preview() {
    final field = TapformTextField(
      key: ValueKey(_previewKey),
      type: _type,
      variant: _variant,
      size: _size,
      shape: _shape,
      labelPlacement: _placement,
      label: 'Label',
      hintText: 'Type something',
      helperText: _helper,
      errorText: _error,
      warningText: _warning,
      successText: _success,
      isRequired: _required,
      showClearButton: _clear,
      showCounter: _counter,
      maxLength: _counter ? 40 : null,
      isLoading: _loading,
      enabled: _enabled,
      readOnly: _readOnly,
      isDense: _dense,
      prefixIcon: _prefixIcon ? const Icon(Icons.person_outline) : null,
      enableAnimation: _animate,
      enableFocusGlow: _glow,
      enableErrorShake: _shake,
      validateOnFocusLost: true,
    );
    if (!_backdrop) return field;
    return _Backdrop(child: field);
  }

  String _code() {
    final lines = <String>[];
    void add(String line) => lines.add('  $line,');
    if (_type != TapformTextFieldType.text) {
      add('type: TapformTextFieldType.${_enumName(_type)}');
    }
    add('variant: TapformTextFieldVariant.${_enumName(_variant)}');
    if (_size != TapformTextFieldSize.medium) {
      add('size: TapformTextFieldSize.${_enumName(_size)}');
    }
    if (_shape != null) add('shape: TapformTextFieldShape.${_shape!.name}');
    if (_placement != TapformLabelPlacement.inside) {
      add('labelPlacement: TapformLabelPlacement.${_placement.name}');
    }
    add("label: 'Label'");
    add("hintText: 'Type something'");
    switch (_message) {
      case _Message.none:
        break;
      case _Message.helper:
        add("helperText: 'Helper text'");
      case _Message.error:
        add("errorText: 'Something is not right'");
      case _Message.warning:
        add("warningText: 'Double-check this value'");
      case _Message.success:
        add("successText: 'Looks good'");
    }
    if (_required) add('isRequired: true');
    if (_clear) add('showClearButton: true');
    if (_counter) {
      add('showCounter: true');
      add('maxLength: 40');
    }
    if (_loading) add('isLoading: true');
    if (!_enabled) add('enabled: false');
    if (_readOnly) add('readOnly: true');
    if (_dense) add('isDense: true');
    if (_prefixIcon) add('prefixIcon: const Icon(Icons.person_outline)');
    if (!_animate) add('enableAnimation: false');
    if (_glow) add('enableFocusGlow: true');
    if (!_shake) add('enableErrorShake: false');
    add('validateOnFocusLost: true');
    return 'TapformTextField(\n${lines.join('\n')}\n)';
  }

  Widget _choice<T>({
    required String label,
    required List<T> values,
    required T selected,
    required String Function(T) name,
    required ValueChanged<T> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final value in values)
                ChoiceChip(
                  label: Text(name(value)),
                  selected: value == selected,
                  onSelected: (_) => setState(() => onSelected(value)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: (selected) => setState(() => onChanged(selected)),
    );
  }

  Widget _controls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _choice<TapformTextFieldVariant>(
          label: 'Variant',
          values: TapformTextFieldVariant.values,
          selected: _variant,
          name: _enumName,
          onSelected: (v) => _variant = v,
        ),
        _choice<TapformTextFieldType>(
          label: 'Input type',
          values: TapformTextFieldType.values,
          selected: _type,
          name: _enumName,
          onSelected: (v) {
            _type = v;
            _previewKey++;
          },
        ),
        _choice<TapformTextFieldSize>(
          label: 'Size',
          values: TapformTextFieldSize.values,
          selected: _size,
          name: _enumName,
          onSelected: (v) => _size = v,
        ),
        _choice<TapformTextFieldShape?>(
          label: 'Shape',
          values: [null, ...TapformTextFieldShape.values],
          selected: _shape,
          name: (v) => v?.name ?? 'variant default',
          onSelected: (v) => _shape = v,
        ),
        _choice<_Message>(
          label: 'Message',
          values: _Message.values,
          selected: _message,
          name: _enumName,
          onSelected: (v) => _message = v,
        ),
        _choice<TapformLabelPlacement>(
          label: 'Label placement',
          values: TapformLabelPlacement.values,
          selected: _placement,
          name: _enumName,
          onSelected: (v) => _placement = v,
        ),
        Text('Options', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _toggle('Required', _required, (v) => _required = v),
            _toggle('Clear button', _clear, (v) => _clear = v),
            _toggle('Counter', _counter, (v) => _counter = v),
            _toggle('Loading', _loading, (v) => _loading = v),
            _toggle('Enabled', _enabled, (v) => _enabled = v),
            _toggle('Read-only', _readOnly, (v) => _readOnly = v),
            _toggle('Dense', _dense, (v) => _dense = v),
            _toggle('Prefix icon', _prefixIcon, (v) => _prefixIcon = v),
            _toggle('Animations', _animate, (v) => _animate = v),
            _toggle('Focus glow', _glow, (v) => _glow = v),
            _toggle('Error shake', _shake, (v) => _shake = v),
            _toggle('Colourful backdrop', _backdrop, (v) => _backdrop = v),
          ],
        ),
      ],
    );
  }

  Widget _playground(bool wide) {
    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _preview(),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TapformButton(
            label: 'Reset preview',
            variant: TapformButtonVariant.text,
            size: TapformButtonSize.small,
            onPressed: () => setState(() => _previewKey++),
          ),
        ),
        const SizedBox(height: 8),
        CodeBlock(_code()),
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [preview, const SizedBox(height: 16), _controls()],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: _controls()),
        const SizedBox(width: 24),
        Expanded(flex: 6, child: preview),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Section(title: 'Playground', children: [_playground(wide)]),
            Section(
              title: 'Variants',
              children: [
                _Grid(
                  wide: wide,
                  children: [
                    for (final variant in TapformTextFieldVariant.values)
                      _wrapGlass(
                        variant,
                        TapformTextField(
                          variant: variant,
                          label: variant.name,
                          hintText: 'Hint',
                          prefixIcon: const Icon(Icons.search),
                          showClearButton: true,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Section(
              title: 'Input types',
              children: [
                _Grid(
                  wide: wide,
                  children: const [
                    TapformTextField(label: 'Text', hintText: 'Any text'),
                    TapformTextField.email(label: 'Email'),
                    TapformTextField.password(
                      label: 'Password',
                      showStrengthIndicator: true,
                    ),
                    TapformTextField.search(hintText: 'Search products'),
                    TapformTextField.phone(
                      label: 'Phone',
                      phoneOptions: TapformPhoneOptions(
                        initialCountry: TapformCountry.cambodia,
                      ),
                    ),
                    TapformTextField.number(
                      label: 'Quantity',
                      helperText: 'Whole numbers only',
                    ),
                    TapformTextField.currency(
                      label: 'Price (USD)',
                      currencyOptions: TapformCurrencyOptions.usd,
                    ),
                    TapformTextField.currency(
                      label: 'Price (KHR)',
                      currencyOptions: TapformCurrencyOptions.khr,
                    ),
                    TapformTextField.url(
                      label: 'Website',
                      normalizeUrl: true,
                      helperText: 'https:// is added for you',
                    ),
                    TapformTextField.percentage(label: 'Discount'),
                    TapformTextField.creditCard(
                      label: 'Card number',
                      helperText: 'Test number: 4242 4242 4242 4242',
                    ),
                    TapformTextField.multiline(
                      label: 'Notes',
                      maxLength: 280,
                      showCounter: true,
                    ),
                  ],
                ),
              ],
            ),
            Section(
              title: 'Specialised fields',
              children: [
                _Grid(
                  wide: wide,
                  children: [
                    const TapformDateField(label: 'Date'),
                    const TapformTimeField(label: 'Time'),
                    const TapformDropdownField<String>(
                      label: 'Dropdown',
                      items: [
                        TapformDropdownItem(value: 'a', label: 'Option A'),
                        TapformDropdownItem(value: 'b', label: 'Option B'),
                        TapformDropdownItem(value: 'c', label: 'Option C'),
                      ],
                    ),
                    const TapformDropdownField<String>.multiple(
                      label: 'Multi-select',
                      searchable: true,
                      items: [
                        TapformDropdownItem(value: 'red', label: 'Red'),
                        TapformDropdownItem(value: 'green', label: 'Green'),
                        TapformDropdownItem(value: 'blue', label: 'Blue'),
                      ],
                    ),
                    TapformAutocompleteField<String>(
                      label: 'Autocomplete',
                      hintText: 'Try "a"',
                      suggestionsBuilder: (query) => const [
                        'Apple',
                        'Apricot',
                        'Avocado',
                        'Banana',
                        'Cherry',
                      ].where(
                        (f) => f.toLowerCase().contains(query.toLowerCase()),
                      ),
                    ),
                    const TapformTagsField<String>(
                      label: 'Tags',
                      initialValue: ['flutter', 'dart'],
                    ),
                    const TapformFileField(
                      label: 'File',
                      picker: fakeFilePicker,
                    ),
                    TapformQuantityField(
                      label: 'Quantity',
                      value: _quantity,
                      max: 20,
                      onChanged: (v) => setState(() => _quantity = v),
                    ),
                    const TapformOtpField(label: 'OTP'),
                    const TapformPinField(label: 'PIN'),
                  ],
                ),
              ],
            ),
            Section(
              title: 'States',
              children: [
                _Grid(
                  wide: wide,
                  children: const [
                    TapformTextField(label: 'Idle', hintText: 'Hint'),
                    TapformTextField(label: 'Filled', initialValue: 'Ada'),
                    TapformTextField(
                      label: 'Read-only',
                      initialValue: 'You can copy this',
                      readOnly: true,
                    ),
                    TapformTextField(
                      label: 'Disabled',
                      initialValue: 'Not editable',
                      enabled: false,
                    ),
                    TapformTextField(
                      label: 'Loading',
                      initialValue: 'Checking…',
                      isLoading: true,
                    ),
                    TapformTextField(
                      label: 'Success',
                      initialValue: 'ada_lovelace',
                      successText: 'Username is available',
                    ),
                    TapformTextField(
                      label: 'Warning',
                      initialValue: 'ada@example',
                      warningText: 'Is the domain complete?',
                    ),
                    TapformTextField(
                      label: 'Error',
                      initialValue: 'ada',
                      errorText: 'This username is already taken',
                    ),
                  ],
                ),
              ],
            ),
            Section(
              title: 'Sizes',
              children: [
                for (final size in TapformTextFieldSize.values) ...[
                  TapformTextField(
                    size: size,
                    hintText: '${size.name} '
                        '(${_heights[size]!.toStringAsFixed(0)} dp)',
                    prefixIcon: const Icon(Icons.tag),
                  ),
                  gap,
                ],
              ],
            ),
          ],
        );
      },
    );
  }

  static const _heights = {
    TapformTextFieldSize.extraSmall: 32.0,
    TapformTextFieldSize.small: 40.0,
    TapformTextFieldSize.medium: 48.0,
    TapformTextFieldSize.large: 56.0,
    TapformTextFieldSize.extraLarge: 64.0,
  };

  static Widget _wrapGlass(TapformTextFieldVariant variant, Widget child) {
    if (variant != TapformTextFieldVariant.glass) return child;
    return _Backdrop(child: child);
  }
}

/// A two-column grid on wide screens and a single column otherwise.
class _Grid extends StatelessWidget {
  const _Grid({required this.wide, required this.children});

  final bool wide;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = wide ? 2 : 1;
        const spacing = 16.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// A colourful background that shows off the glass variant.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF7F7FD5), Color(0xFF86A8E7), Color(0xFF91EAE4)],
        ),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
