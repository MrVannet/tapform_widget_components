import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../main.dart';
import 'code_block.dart';
import 'demo_fonts.dart';
import 'section.dart';

/// Background colours offered by the style editor; `null` follows the theme.
const _backgrounds = <String, Color?>{
  'Theme': null,
  'Indigo': Color(0xFF3949AB),
  'Teal': Color(0xFF00796B),
  'Coral': Color(0xFFE64A19),
  'Rose': Color(0xFFC2185B),
  'Sun': Color(0xFFFDD835),
  'Ink': Color(0xFF212121),
};

/// Text colours offered by the style editor; `null` picks white or black,
/// whichever reads better on the background.
const _textColors = <String, Color?>{
  'Auto': null,
  'White': Color(0xFFFFFFFF),
  'Black': Color(0xFF111111),
  'Yellow': Color(0xFFFFD54F),
  'Mint': Color(0xFFA7FFEB),
  'Navy': Color(0xFF0D47A1),
};

const _shapes = <String, TapformButtonShape>{
  'Rounded': TapformButtonShape.rounded,
  'Squircle': TapformButtonShape.squircle,
  'Stadium': TapformButtonShape.stadium,
  'Square': TapformButtonShape.square,
};

const _weights = <String, FontWeight>{
  'Regular': FontWeight.w400,
  'Medium': FontWeight.w500,
  'Bold': FontWeight.w700,
};

enum _Plan {
  free('Free', Color(0xFF546E7A)),
  pro('Pro', Color(0xFF5E35B1)),
  business('Business', Color(0xFFEF6C00));

  const _Plan(this.label, this.color);

  final String label;
  final Color color;
}

/// Shows how to customise colours and fonts: a live style editor with
/// generated code, followed by short samples for common cases.
class StylesPage extends StatefulWidget {
  /// Creates the styles page.
  const StylesPage({super.key, required this.settings});

  /// Current app-wide settings; used to tell whether the theme registers the
  /// `danger` custom variant.
  final StyleSettings settings;

  @override
  State<StylesPage> createState() => _StylesPageState();
}

class _StylesPageState extends State<StylesPage> {
  String _background = 'Indigo';
  String _textColor = 'Auto';
  String _shape = 'Rounded';
  String _font = 'System';
  String _weight = 'Medium';
  double _fontSize = 16;
  double _letterSpacing = 0.5;
  double _radius = 12;
  double _borderWidth = 0;
  bool _tintField = true;
  _Plan _plan = _Plan.pro;

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------
  // Live editor values

  Color? get _backgroundColor => _backgrounds[_background];

  /// White or black, whichever reads better on [background].
  static Color _readableOn(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? Colors.white
          : Colors.black;

  TextStyle get _textStyle {
    final font = demoFonts[_font]!;
    return TextStyle(
      fontFamily: font.family,
      fontFamilyFallback: font.fallback.isEmpty ? null : font.fallback,
      fontSize: _fontSize,
      fontWeight: _weights[_weight],
      letterSpacing: _letterSpacing,
    );
  }

  /// The chosen text colour, or the automatic one; `null` follows the
  /// theme (theme background with automatic text).
  Color? get _foregroundColor {
    final background = _backgroundColor;
    return _textColors[_textColor] ??
        (background == null ? null : _readableOn(background));
  }

  TapformButtonShape get _buttonShape => _shapes[_shape]!;

  /// Whether the corner radius applies to the chosen shape.
  bool get _usesRadius =>
      _buttonShape == TapformButtonShape.rounded ||
      _buttonShape == TapformButtonShape.squircle;

  /// WCAG contrast between [a] and [b], from 1 to 21.
  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  TapformButtonStyle get _buttonStyle {
    final foreground = _foregroundColor;
    return TapformButtonStyle(
      backgroundColor: _backgroundColor,
      foregroundColor: foreground,
      shape: _buttonShape,
      borderRadius: _usesRadius ? _radius : null,
      borderWidth: _borderWidth == 0 ? null : _borderWidth,
      borderColor: _borderWidth == 0 ? null : foreground,
      textStyle: _textStyle,
    );
  }

  TapformTextFieldStyle _fieldStyle(ColorScheme scheme) {
    final accent = _backgroundColor ?? scheme.primary;
    return TapformTextFieldStyle(
      borderType: TapformInputBorderType.outline,
      borderRadius: _radius,
      fillColor: _tintField ? accent.withValues(alpha: 0.08) : null,
      focusedBorderColor: accent,
      textStyle: _textStyle.copyWith(fontWeight: FontWeight.w400),
      labelStyle: TextStyle(
        fontFamily: _textStyle.fontFamily,
        fontFamilyFallback: _textStyle.fontFamilyFallback,
      ),
    );
  }

  static String _hex(Color color) {
    String channel(double value) =>
        (value * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    return 'Color(0x${channel(color.a)}${channel(color.r)}'
        '${channel(color.g)}${channel(color.b)})';
  }

  static String _colorCode(Color color) {
    if (color == Colors.white) return 'Colors.white';
    if (color == Colors.black) return 'Colors.black';
    return _hex(color);
  }

  String get _code {
    final background = _backgroundColor;
    final foreground = _foregroundColor;
    final font = demoFonts[_font]!;
    final weight = _weights[_weight]!.value;
    final lines = <String>[
      'TapformButton.primary(',
      "  label: 'Save changes',",
      '  leadingIcon: const Icon(Icons.check),',
      '  isFullWidth: true,',
      '  style: TapformButtonStyle(',
      if (background != null) '    backgroundColor: ${_hex(background)},',
      if (foreground != null)
        '    foregroundColor: ${_colorCode(foreground)}, // text and icons',
      if (_buttonShape != TapformButtonShape.rounded)
        '    shape: TapformButtonShape.${_buttonShape.name},',
      if (_usesRadius) '    borderRadius: ${_radius.toStringAsFixed(0)},',
      if (_borderWidth > 0) ...[
        '    borderWidth: ${_borderWidth.toStringAsFixed(1)},',
        if (foreground != null) '    borderColor: ${_colorCode(foreground)},',
      ],
      '    textStyle: TextStyle(',
      if (font.family != null)
        "      fontFamily: '${font.family}', // or a font bundled in pubspec.yaml",
      '      fontSize: ${_fontSize.toStringAsFixed(0)},',
      '      fontWeight: FontWeight.w$weight,',
      '      letterSpacing: ${_letterSpacing.toStringAsFixed(1)},',
      '    ),',
      '  ),',
      '  onPressed: save,',
      ')',
    ];
    return lines.join('\n');
  }

  // ---------------------------------------------------------------------
  // Layout

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _editorSection(),
        _sample(
          title: '1. Style one button',
          description: 'Pass a TapformButtonStyle to style. Anything you '
              'leave out comes from the theme.',
          preview: TapformButton.primary(
            label: 'Pay now',
            leadingIcon: const Icon(Icons.lock),
            isFullWidth: true,
            style: const TapformButtonStyle(
              backgroundColor: Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              borderRadius: 14,
              textStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            onPressed: () => _snack('Paid'),
          ),
          code: '''
TapformButton.primary(
  label: 'Pay now',
  leadingIcon: const Icon(Icons.lock),
  isFullWidth: true,
  style: const TapformButtonStyle(
    backgroundColor: Color(0xFF1B5E20),
    foregroundColor: Colors.white,
    borderRadius: 14,
    textStyle: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  ),
  onPressed: pay,
)''',
        ),
        _sample(
          title: '2. Radius, font and text colour',
          description: 'Mix borderRadius (or shape, or customShape for each '
              'corner), textStyle and foregroundColor. foregroundColor '
              'colours the text and the icons.',
          preview: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TapformButton.primary(
                label: 'SHOP NOW',
                style: const TapformButtonStyle(
                  backgroundColor: Color(0xFF111111),
                  foregroundColor: Color(0xFFFFD54F),
                  borderRadius: 0,
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                onPressed: () => _snack('Shop'),
              ),
              const SizedBox(height: 12),
              TapformButton.primary(
                label: 'Read the story',
                style: TapformButtonStyle(
                  backgroundColor: const Color(0xFFE3F2FD),
                  foregroundColor: const Color(0xFF0D47A1),
                  borderRadius: 24,
                  textStyle: TextStyle(
                    fontFamily: demoFonts['Serif']!.family,
                    fontFamilyFallback: demoFonts['Serif']!.fallback,
                    fontSize: 17,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                onPressed: () => _snack('Reading'),
              ),
              const SizedBox(height: 12),
              TapformButton.primary(
                label: 'Add to cart',
                leadingIcon: const Icon(Icons.add_shopping_cart),
                shape: TapformButtonShape.squircle,
                style: TapformButtonStyle(
                  backgroundColor: const Color(0xFFFFE0B2),
                  foregroundColor: const Color(0xFFBF360C),
                  borderColor: const Color(0xFFBF360C),
                  borderWidth: 2,
                  borderRadius: 16,
                  textStyle: TextStyle(
                    fontFamily: demoFonts['Mono']!.family,
                    fontFamilyFallback: demoFonts['Mono']!.fallback,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () => _snack('Added'),
              ),
              const SizedBox(height: 12),
              TapformButton.primary(
                label: 'Send message',
                trailingIcon: const Icon(Icons.send),
                style: const TapformButtonStyle(
                  backgroundColor: Color(0xFF00796B),
                  foregroundColor: Colors.white,
                  customShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                  textStyle: TextStyle(fontSize: 16),
                ),
                onPressed: () => _snack('Sent'),
              ),
            ],
          ),
          code: '''
// Sharp corners, heavy spaced capitals, yellow text
TapformButton.primary(
  label: 'SHOP NOW',
  style: const TapformButtonStyle(
    backgroundColor: Color(0xFF111111),
    foregroundColor: Color(0xFFFFD54F),
    borderRadius: 0,
    textStyle: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2),
  ),
  onPressed: shop,
)

// Very round corners, italic serif font, navy text
TapformButton.primary(
  label: 'Read the story',
  style: const TapformButtonStyle(
    backgroundColor: Color(0xFFE3F2FD),
    foregroundColor: Color(0xFF0D47A1),
    borderRadius: 24,
    textStyle: TextStyle(
      fontFamily: 'serif',
      fontSize: 17,
      fontStyle: FontStyle.italic,
    ),
  ),
  onPressed: read,
)

// Squircle with a border; the text, icon and border share one colour
TapformButton.primary(
  label: 'Add to cart',
  leadingIcon: const Icon(Icons.add_shopping_cart),
  shape: TapformButtonShape.squircle,
  style: const TapformButtonStyle(
    backgroundColor: Color(0xFFFFE0B2),
    foregroundColor: Color(0xFFBF360C),
    borderColor: Color(0xFFBF360C),
    borderWidth: 2,
    borderRadius: 16,
    textStyle: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600),
  ),
  onPressed: addToCart,
)

// A different radius for each corner
TapformButton.primary(
  label: 'Send message',
  trailingIcon: const Icon(Icons.send),
  style: const TapformButtonStyle(
    backgroundColor: Color(0xFF00796B),
    foregroundColor: Colors.white,
    customShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(4),
      ),
    ),
    textStyle: TextStyle(fontSize: 16),
  ),
  onPressed: send,
)''',
        ),
        _sample(
          title: '3. Change the colour from app state',
          description: 'Build the style from your own values. When they '
              'change, the button animates to the new colour.',
          preview: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_Plan>(
                segments: [
                  for (final plan in _Plan.values)
                    ButtonSegment(value: plan, label: Text(plan.label)),
                ],
                selected: {_plan},
                onSelectionChanged: (selection) =>
                    setState(() => _plan = selection.single),
              ),
              const SizedBox(height: 12),
              TapformButton.primary(
                label: 'Upgrade to ${_plan.label}',
                trailingIcon: const Icon(Icons.arrow_forward),
                isFullWidth: true,
                style: TapformButtonStyle(
                  backgroundColor: _plan.color,
                  foregroundColor: Colors.white,
                  iconPosition: TapformIconPosition.edges,
                ),
                onPressed: () => _snack('Upgrading to ${_plan.label}'),
              ),
            ],
          ),
          code: '''
enum Plan {
  free('Free', Color(0xFF546E7A)),
  pro('Pro', Color(0xFF5E35B1)),
  business('Business', Color(0xFFEF6C00));

  const Plan(this.label, this.color);
  final String label;
  final Color color;
}

// In build(), with `plan` kept in your state:
TapformButton.primary(
  label: 'Upgrade to \${plan.label}',
  trailingIcon: const Icon(Icons.arrow_forward),
  isFullWidth: true,
  style: TapformButtonStyle(
    backgroundColor: plan.color,
    foregroundColor: Colors.white,
    iconPosition: TapformIconPosition.edges,
  ),
  onPressed: upgrade,
)''',
        ),
        _themeSample(),
        _sample(
          title: '5. Style a text field',
          description: 'TapformTextFieldStyle sets the fill, border colours '
              'and fonts of a field.',
          preview: TapformTextField(
            label: 'Promo code',
            hint: 'SUMMER25',
            style: TapformTextFieldStyle(
              borderType: TapformInputBorderType.outline,
              borderRadius: 12,
              fillColor: Colors.amber.withValues(alpha: 0.12),
              borderColor: Colors.amber.shade700,
              focusedBorderColor: Colors.amber.shade800,
              cursorColor: Colors.amber.shade800,
              textStyle: const TextStyle(
                fontFamily: 'monospace',
                fontFamilyFallback: ['Menlo', 'Consolas', 'Courier'],
                fontSize: 18,
                letterSpacing: 2,
              ),
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          code: '''
TapformTextField(
  label: 'Promo code',
  hint: 'SUMMER25',
  style: TapformTextFieldStyle(
    borderType: TapformInputBorderType.outline,
    borderRadius: 12,
    fillColor: Colors.amber.withValues(alpha: 0.12),
    borderColor: Colors.amber.shade700,
    focusedBorderColor: Colors.amber.shade800,
    cursorColor: Colors.amber.shade800,
    textStyle: const TextStyle(
      fontFamily: 'monospace',
      fontSize: 18,
      letterSpacing: 2,
    ),
    labelStyle: const TextStyle(fontWeight: FontWeight.w600),
  ),
)''',
        ),
        _sample(
          title: '6. Use your own font everywhere',
          description: 'Add the font files to your app, then set the family '
              'once in the theme. fontFamily only names fonts that are '
              'bundled with the app or installed on the device.',
          code: '''
# pubspec.yaml
flutter:
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-SemiBold.ttf
          weight: 600

// ThemeData
ThemeData(
  extensions: [
    TapformComponentsTheme(
      button: TapformButtonThemeData(
        style: TapformButtonStyle(
          textStyle: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      textField: TapformTextFieldStyle(
        textStyle: TextStyle(fontFamily: 'Poppins'),
        labelStyle: TextStyle(fontFamily: 'Poppins'),
      ),
    ),
  ],
)

// Or from JSON (see the JSON tab):
// {"button": {"style": {"textStyle": {"fontFamily": "Poppins", "fontWeight": 600}}}}''',
        ),
      ],
    );
  }

  Widget _editorSection() {
    final scheme = Theme.of(context).colorScheme;
    return Section(
      title: 'Live style editor',
      children: [
        const Text('Pick colours and fonts; the button, the field and the '
            'code update as you go.'),
        const SizedBox(height: 12),
        _chips('Background', _backgrounds.keys, _background, (value) {
          setState(() => _background = value);
        }),
        _chips('Text colour', _textColors.keys, _textColor, (value) {
          setState(() => _textColor = value);
        }),
        _chips('Font', demoFonts.keys, _font, (v) => setState(() => _font = v)),
        _chips('Weight', _weights.keys, _weight, (value) {
          setState(() => _weight = value);
        }),
        _slider('Font size', _fontSize, 12, 22, (value) {
          setState(() => _fontSize = value);
        }, divisions: 10),
        _slider('Letter spacing', _letterSpacing, 0, 3, (value) {
          setState(() => _letterSpacing = value);
        }, divisions: 6, format: (v) => v.toStringAsFixed(1)),
        _chips(
            'Shape', _shapes.keys, _shape, (v) => setState(() => _shape = v)),
        _slider(
          'Corner radius',
          _radius,
          0,
          32,
          _usesRadius ? (value) => setState(() => _radius = value) : null,
          divisions: 16,
        ),
        _slider('Border width', _borderWidth, 0, 3, (value) {
          setState(() => _borderWidth = value);
        }, divisions: 6, format: (v) => v.toStringAsFixed(1)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Tint the text field'),
          value: _tintField,
          onChanged: (value) => setState(() => _tintField = value),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TapformTextField(label: 'Full name', style: _fieldStyle(scheme)),
              const SizedBox(height: 16),
              TapformButton.primary(
                label: 'Save changes',
                leadingIcon: const Icon(Icons.check),
                isFullWidth: true,
                style: _buttonStyle,
                onPressed: () => _snack('Saved'),
              ),
            ],
          ),
        ),
        _contrastNote(scheme),
        const SizedBox(height: 12),
        CodeBlock(_code),
      ],
    );
  }

  /// Warns when the chosen text colour is hard to read on the background.
  Widget _contrastNote(ColorScheme scheme) {
    final ratio = _contrast(
      _foregroundColor ?? scheme.onPrimary,
      _backgroundColor ?? scheme.primary,
    );
    if (ratio >= 4.5) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: scheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Low contrast (${ratio.toStringAsFixed(1)}:1): the text may be '
              'hard to read. Aim for 4.5:1 or more.',
              style: TextStyle(color: scheme.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeSample() {
    final jsonTheme = widget.settings.jsonTheme;
    final registered = jsonTheme == null ||
        (jsonTheme.button?.customVariants.containsKey('danger') ?? false);
    return _sample(
      title: '4. Reuse a named style from the theme',
      description: 'Register a style once in the theme and use it by name. '
          'This app registers "danger" in main.dart.',
      preview: registered
          ? TapformButton(
              label: 'Delete account',
              customVariant: 'danger',
              leadingIcon: const Icon(Icons.delete_outline),
              isFullWidth: true,
              onPressed: () => _snack('Deleted'),
            )
          : const Text('The active JSON theme has no "danger" variant.'),
      code: '''
// ThemeData
final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
ThemeData(
  colorScheme: scheme,
  extensions: [
    TapformComponentsTheme(
      button: TapformButtonThemeData(
        customVariants: {
          'danger': TapformButtonStyle(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
        },
      ),
    ),
  ],
)

// Anywhere in the app
TapformButton(
  label: 'Delete account',
  customVariant: 'danger',
  leadingIcon: const Icon(Icons.delete_outline),
  onPressed: deleteAccount,
)''',
    );
  }

  // ---------------------------------------------------------------------
  // Building blocks

  Widget _sample({
    required String title,
    required String description,
    Widget? preview,
    required String code,
  }) {
    return Section(
      title: title,
      children: [
        Text(description),
        const SizedBox(height: 12),
        if (preview != null) ...[preview, const SizedBox(height: 12)],
        CodeBlock(code),
      ],
    );
  }

  Widget _chips(
    String label,
    Iterable<String> options,
    String selected,
    ValueChanged<String> onSelected,
  ) {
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
              for (final option in options)
                ChoiceChip(
                  label: Text(option),
                  avatar: _swatch(label, option),
                  selected: option == selected,
                  onSelected: (_) => onSelected(option),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// A colour dot for the colour chips.
  Widget? _swatch(String label, String option) {
    final color = switch (label) {
      'Background' => _backgrounds[option],
      'Text colour' => _textColors[option],
      _ => null,
    };
    if (color == null) return null;
    return CircleAvatar(
      backgroundColor: color,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double>? onChanged, {
    int? divisions,
    String Function(double)? format,
  }) {
    final text = (format ?? (v) => v.toStringAsFixed(0))(value);
    return Row(
      children: [
        SizedBox(width: 120, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: text,
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 32, child: Text(text, textAlign: TextAlign.end)),
      ],
    );
  }
}
