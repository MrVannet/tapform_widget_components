import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../main.dart';
import 'code_block.dart';
import 'demo_fonts.dart';
import 'section.dart';

/// The nine button types shown in the playground.
enum ButtonKind {
  primary('Primary'),
  tonal('Tonal'),
  outlined('Outlined'),
  pill('Pill'),
  gradient('Gradient'),
  icon('Icon'),
  stepper('Stepper'),
  loading('Loading'),
  glass('Glass');

  const ButtonKind(this.label);

  /// Name shown in the selector.
  final String label;
}

enum _GradientKind { linear, radial, sweep }

const _gradientPresets = <String, List<Color>>{
  'Sunset': [Color(0xFFB3261E), Color(0xFFE65100)],
  'Ocean': [Color(0xFF0D47A1), Color(0xFF006064)],
  'Aurora': [Color(0xFF4A148C), Color(0xFF1B5E20)],
};

const _accents = <String, Color?>{
  'Theme': null,
  'Coral': Color(0xFFC62828),
  'Emerald': Color(0xFF1B5E20),
  'Violet': Color(0xFF4527A0),
};

/// An interactive gallery of every button type, with live style controls,
/// a preview and copyable code.
class ButtonsPage extends StatefulWidget {
  /// Creates the buttons page.
  const ButtonsPage({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  /// Current app-wide style settings.
  final StyleSettings settings;

  /// Called with new app-wide style settings.
  final ValueChanged<StyleSettings> onChanged;

  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<ButtonsPage> {
  ButtonKind _kind = ButtonKind.primary;
  TapformButtonSize _size = TapformButtonSize.medium;
  TapformButtonShape? _shape;
  String _accent = 'Theme';
  bool _enabled = true;
  bool _animate = true;
  bool _haptics = false;
  bool _loading = false;
  bool _fullWidth = false;
  bool _icons = true;
  String _font = 'System';
  String _gradientPreset = 'Sunset';
  _GradientKind _gradientKind = _GradientKind.linear;
  bool _animateGradient = false;
  double _blur = 12;
  double _glassOpacity = 0.3;
  bool _glassFallback = false;
  int _quantity = 1;

  static const _seeds = <String, Color>{
    'Indigo': Colors.indigo,
    'Teal': Colors.teal,
    'Orange': Colors.deepOrange,
    'Pink': Colors.pink,
  };

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _succeed() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) _snack('Saved');
  }

  Future<void> _fail() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    throw StateError('The server is unavailable');
  }

  // ---------------------------------------------------------------------
  // Playground values

  Color? get _accentColor => _accents[_accent];

  Color _onAccent(Color color) =>
      color.computeLuminance() > 0.4 ? Colors.black : Colors.white;

  Gradient get _gradient {
    final colors = _gradientPresets[_gradientPreset]!;
    return switch (_gradientKind) {
      _GradientKind.linear => LinearGradient(colors: colors),
      _GradientKind.radial => RadialGradient(colors: colors, radius: 1.6),
      _GradientKind.sweep => SweepGradient(colors: [...colors, colors.first]),
    };
  }

  TapformButtonMotion get _motion => TapformButtonMotion(
        enableAnimation: _animate,
        enableHapticFeedback: _haptics,
      );

  TapformGlassStyle get _glass => TapformGlassStyle(
        blurSigma: _blur,
        opacity: _glassOpacity,
        useFallback: _glassFallback,
      );

  TapformButtonStyle? get _accentStyle {
    final accent = _accentColor;
    if (accent == null) return null;
    return switch (_kind) {
      ButtonKind.outlined => TapformButtonStyle(
          foregroundColor: accent,
          borderColor: accent,
        ),
      ButtonKind.tonal => TapformButtonStyle(
          backgroundColor: accent,
          backgroundOpacity: 0.16,
          foregroundColor: accent,
        ),
      ButtonKind.glass => TapformButtonStyle(
          glass: TapformGlassStyle(tint: accent),
        ),
      ButtonKind.gradient => null,
      _ => TapformButtonStyle(
          backgroundColor: accent,
          foregroundColor: _onAccent(accent),
        ),
    };
  }

  VoidCallback? get _press => _enabled ? () => _snack('Pressed') : null;

  DemoFont get _demoFont => demoFonts[_font]!;

  /// The button colour accent with the chosen font; `null` when neither is
  /// set, so the theme decides.
  TapformButtonStyle? get _playgroundStyle {
    final font = _demoFont.family == null
        ? null
        : TapformButtonStyle(textStyle: _demoFont.textStyle);
    return _accentStyle?.merge(font) ?? font;
  }

  Widget _buildPlayground() {
    final leading = _icons ? const Icon(Icons.bolt) : null;
    final style = _playgroundStyle;
    return switch (_kind) {
      ButtonKind.primary => TapformButton.primary(
          label: 'Continue',
          size: _size,
          shape: _shape,
          leadingIcon: leading,
          isLoading: _loading ? true : null,
          isFullWidth: _fullWidth,
          style: style,
          motion: _motion,
          onPressed: _press,
        ),
      ButtonKind.tonal => TapformButton.tonal(
          label: 'Add to list',
          size: _size,
          shape: _shape,
          leadingIcon: _icons ? const Icon(Icons.playlist_add) : null,
          isLoading: _loading ? true : null,
          isFullWidth: _fullWidth,
          style: style,
          motion: _motion,
          onPressed: _press,
        ),
      ButtonKind.outlined => TapformButton.outlined(
          label: 'Details',
          size: _size,
          shape: _shape,
          trailingIcon: _icons ? const Icon(Icons.chevron_right) : null,
          isLoading: _loading ? true : null,
          isFullWidth: _fullWidth,
          style: style,
          motion: _motion,
          onPressed: _press,
        ),
      ButtonKind.pill => TapformButton.pill(
          label: 'Follow',
          size: _size,
          leadingIcon: _icons ? const Icon(Icons.person_add) : null,
          isLoading: _loading ? true : null,
          isFullWidth: _fullWidth,
          style: style,
          motion: _motion,
          onPressed: _press,
        ),
      ButtonKind.gradient => TapformButton.gradient(
          label: 'Upgrade',
          gradient: _gradient,
          animateGradient: _animateGradient,
          size: _size,
          shape: _shape,
          leadingIcon: _icons ? const Icon(Icons.auto_awesome) : null,
          isLoading: _loading ? true : null,
          isFullWidth: _fullWidth,
          style: const TapformButtonStyle(
            shadows: [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ).merge(style),
          motion: _motion,
          onPressed: _press,
        ),
      ButtonKind.icon => TapformButton.icon(
          icon: const Icon(Icons.favorite),
          semanticLabel: 'Like',
          tooltip: 'Like',
          variant: TapformButtonVariant.tonal,
          size: _size,
          shape: _shape,
          isLoading: _loading ? true : null,
          style: style,
          motion: _motion,
          onPressed: _press,
        ),
      ButtonKind.stepper => TapformQuantityStepper(
          value: _quantity,
          min: 0,
          max: 10,
          size: _size,
          shape: _shape,
          buttonStyle: _accentStyle,
          valueTextStyle: _demoFont.family == null ? null : _demoFont.textStyle,
          motion: _motion,
          formatter: (value) => '$value',
          onChanged:
              _enabled ? (value) => setState(() => _quantity = value) : null,
        ),
      ButtonKind.loading => TapformButton.loading(
          isLoading: _loading,
          label: 'Pay now',
          loadingText: 'Processing',
          size: _size,
          shape: _shape,
          leadingIcon: _icons ? const Icon(Icons.lock) : null,
          isFullWidth: _fullWidth,
          style: style,
          motion: _motion,
          onPressed: _enabled ? () => setState(() => _loading = true) : null,
        ),
      ButtonKind.glass => TapformButton.glass(
          label: 'Play',
          glass: _glass,
          size: _size,
          shape: _shape,
          leadingIcon: _icons ? const Icon(Icons.play_arrow) : null,
          isLoading: _loading ? true : null,
          isFullWidth: _fullWidth,
          style: style,
          motion: _motion,
          onPressed: _press,
        ),
    };
  }

  // ---------------------------------------------------------------------
  // Code sample

  /// `Color(0xAARRGGBB)` source for [color]. Uses the component accessors,
  /// which, unlike `toARGB32`, exist on Flutter 3.27.
  String _colorCode(Color color) {
    String hex(double c) =>
        (c * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    return 'Color(0x${hex(color.a)}${hex(color.r)}${hex(color.g)}'
        '${hex(color.b)})';
  }

  String get _code {
    final lines = <String>[];
    void add(String line) => lines.add('  $line');
    final constructor = switch (_kind) {
      ButtonKind.stepper => 'TapformQuantityStepper',
      _ => 'TapformButton.${_kind.name}',
    };

    switch (_kind) {
      case ButtonKind.stepper:
        add('value: quantity,');
        add('min: 0,');
        add('max: 10,');
      case ButtonKind.icon:
        add('icon: const Icon(Icons.favorite),');
        add("semanticLabel: 'Like',");
        add("tooltip: 'Like',");
        add('variant: TapformButtonVariant.tonal,');
      case ButtonKind.loading:
        add('isLoading: $_loading,');
        add("label: 'Pay now',");
        add("loadingText: 'Processing',");
      default:
        add("label: 'Continue',");
    }
    if (_kind == ButtonKind.gradient) {
      final colors = _gradientPresets[_gradientPreset]!.map(_colorCode);
      final type = switch (_gradientKind) {
        _GradientKind.linear => 'LinearGradient',
        _GradientKind.radial => 'RadialGradient',
        _GradientKind.sweep => 'SweepGradient',
      };
      add('gradient: $type(colors: [${colors.join(', ')}]),');
      if (_animateGradient) add('animateGradient: true,');
    }
    if (_kind == ButtonKind.glass) {
      add('glass: const TapformGlassStyle(');
      add('  blurSigma: ${_blur.toStringAsFixed(0)},');
      add('  opacity: ${_glassOpacity.toStringAsFixed(2)},');
      if (_glassFallback) add('  useFallback: true,');
      add('),');
    }
    if (_size != TapformButtonSize.medium) {
      add('size: TapformButtonSize.${_size.name},');
    }
    if (_shape != null && _kind != ButtonKind.pill) {
      add('shape: TapformButtonShape.${_shape!.name},');
    }
    final accent = _accentColor;
    final family = _demoFont.family;
    final hasText = _kind != ButtonKind.icon && _kind != ButtonKind.stepper;
    final styleProperties = [
      if (accent != null && _kind != ButtonKind.gradient)
        switch (_kind) {
          ButtonKind.outlined => 'borderColor: ${_colorCode(accent)}',
          ButtonKind.glass =>
            'glass: TapformGlassStyle(tint: ${_colorCode(accent)})',
          _ => 'backgroundColor: ${_colorCode(accent)}',
        },
      if (family != null && hasText)
        "textStyle: TextStyle(fontFamily: '$family')",
    ];
    if (styleProperties.isNotEmpty) {
      final key = _kind == ButtonKind.stepper ? 'buttonStyle' : 'style';
      if (styleProperties.length == 1) {
        add('$key: TapformButtonStyle(${styleProperties.single}),');
      } else {
        add('$key: TapformButtonStyle(');
        for (final property in styleProperties) {
          add('  $property,');
        }
        add('),');
      }
    }
    if (family != null && _kind == ButtonKind.stepper) {
      add("valueTextStyle: TextStyle(fontFamily: '$family'),");
    }
    if (_loading &&
        _kind != ButtonKind.loading &&
        _kind != ButtonKind.stepper) {
      add('isLoading: true,');
    }
    if (_fullWidth && _kind != ButtonKind.icon && _kind != ButtonKind.stepper) {
      add('isFullWidth: true,');
    }
    if (!_animate || _haptics) {
      final parts = [
        if (!_animate) 'enableAnimation: false',
        if (_haptics) 'enableHapticFeedback: true',
      ];
      add('motion: const TapformButtonMotion(${parts.join(', ')}),');
    }
    add(
      _kind == ButtonKind.stepper
          ? 'onChanged: (value) => setState(() => quantity = value),'
          : 'onPressed: () {},',
    );
    return '$constructor(\n${lines.join('\n')}\n)';
  }

  // ---------------------------------------------------------------------
  // Layout

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        if (!wide) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _previewSection(),
              _codeSection(),
              Section(title: 'Controls', children: _controls()),
              _showcase(),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 360,
                  child: Section(title: 'Controls', children: _controls()),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_previewSection(), _codeSection()],
                  ),
                ),
              ],
            ),
            const Divider(height: 48),
            _showcase(),
          ],
        );
      },
    );
  }

  Widget _previewSection() {
    final scheme = Theme.of(context).colorScheme;
    final glass = _kind == ButtonKind.glass;
    return Section(
      title: 'Live preview',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in ButtonKind.values)
              ChoiceChip(
                label: Text(kind.label),
                selected: _kind == kind,
                onSelected: (_) => setState(() => _kind = kind),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          constraints: const BoxConstraints(minHeight: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: glass ? null : scheme.surfaceContainerLow,
            gradient: glass ? const _GlassBackdrop() : null,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: KeyedSubtree(
              key: ValueKey(_kind),
              child: _buildPlayground(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _codeSection() => Section(title: 'Code', children: [CodeBlock(_code)]);

  List<Widget> _controls() {
    final settings = widget.settings;
    Widget chips<T>(String label, Map<String, T> options, T selected,
        ValueChanged<T> onSelected) {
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
                for (final entry in options.entries)
                  ChoiceChip(
                    label: Text(entry.key),
                    selected: entry.value == selected,
                    onSelected: (_) => onSelected(entry.value),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: value,
          onChanged: onChanged,
        );

    Widget slider(
      String label,
      double value,
      double min,
      double max,
      ValueChanged<double> onChanged, {
      int? divisions,
      String Function(double)? format,
    }) {
      return Row(
        children: [
          SizedBox(width: 96, child: Text(label)),
          Expanded(
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              label: (format ?? (v) => v.toStringAsFixed(0))(value),
              onChanged: onChanged,
            ),
          ),
        ],
      );
    }

    return [
      if (settings.jsonTheme != null)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text('A JSON theme is active; reset it on the JSON tab to '
              'use the theme colour and radius controls.'),
        ),
      chips('Theme colour', _seeds, settings.seedColor, (color) {
        widget.onChanged(settings.copyWith(seedColor: color));
      }),
      chips('Button colour', {for (final k in _accents.keys) k: k}, _accent,
          (value) => setState(() => _accent = value)),
      chips(
        'Size',
        {for (final s in TapformButtonSize.values) s.name: s},
        _size,
        (value) => setState(() => _size = value),
      ),
      chips(
        'Shape',
        {
          'Theme': null,
          for (final s in TapformButtonShape.values) s.name: s,
        },
        _shape,
        (value) => setState(() => _shape = value),
      ),
      chips(
        'Font',
        {for (final name in demoFonts.keys) name: name},
        _font,
        (value) => setState(() => _font = value),
      ),
      slider(
        'Radius',
        settings.radius,
        0,
        28,
        (value) => widget.onChanged(settings.copyWith(radius: value)),
        divisions: 14,
      ),
      toggle('Enabled', _enabled, (v) => setState(() => _enabled = v)),
      toggle('Loading', _loading, (v) => setState(() => _loading = v)),
      toggle('Icons', _icons, (v) => setState(() => _icons = v)),
      toggle('Full width', _fullWidth, (v) => setState(() => _fullWidth = v)),
      toggle('Animations', _animate, (v) => setState(() => _animate = v)),
      toggle('Haptic feedback', _haptics, (v) => setState(() => _haptics = v)),
      const Divider(),
      chips(
        'Gradient',
        {for (final k in _gradientPresets.keys) k: k},
        _gradientPreset,
        (value) => setState(() {
          _gradientPreset = value;
          _kind = ButtonKind.gradient;
        }),
      ),
      chips(
        'Gradient type',
        {for (final k in _GradientKind.values) k.name: k},
        _gradientKind,
        (value) => setState(() {
          _gradientKind = value;
          _kind = ButtonKind.gradient;
        }),
      ),
      toggle(
        'Animated gradient',
        _animateGradient,
        (v) => setState(() {
          _animateGradient = v;
          _kind = ButtonKind.gradient;
        }),
      ),
      const Divider(),
      slider('Glass blur', _blur, 0, 40, (v) {
        setState(() {
          _blur = v;
          _kind = ButtonKind.glass;
        });
      }),
      slider(
        'Glass opacity',
        _glassOpacity,
        0,
        1,
        (v) => setState(() {
          _glassOpacity = v;
          _kind = ButtonKind.glass;
        }),
        format: (v) => v.toStringAsFixed(2),
      ),
      toggle(
        'Opaque glass fallback',
        _glassFallback,
        (v) => setState(() {
          _glassFallback = v;
          _kind = ButtonKind.glass;
        }),
      ),
    ];
  }

  /// Every button type in its own section. Labelled buttons fill the
  /// width; icon buttons and the stepper keep their natural size.
  Widget _showcase() {
    final theme = Theme.of(context);
    final danger = widget.settings.jsonTheme == null ||
        (widget.settings.jsonTheme!.button?.customVariants
                .containsKey('danger') ??
            false);

    Widget group(String title, List<Widget> buttons) => Section(
          title: title,
          children: [
            for (final (index, button) in buttons.indexed) ...[
              if (index > 0) const SizedBox(height: 12),
              button,
            ],
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Semantics(
            header: true,
            child: Text('All button types', style: theme.textTheme.titleLarge),
          ),
        ),
        group('Primary', [
          TapformButton.primary(
            label: 'Primary',
            isFullWidth: true,
            onPressed: _press,
          ),
          TapformButton.primary(
            label: 'Continue',
            trailingIcon: const Icon(Icons.arrow_forward),
            isFullWidth: true,
            onPressed: _press,
          ),
          const TapformButton.primary(
            label: 'Disabled',
            isFullWidth: true,
            onPressed: null,
          ),
        ]),
        group('Tonal', [
          TapformButton.tonal(
            label: 'Tonal',
            isFullWidth: true,
            onPressed: _press,
          ),
          TapformButton.tonal(
            label: 'Add to favourites',
            leadingIcon: const Icon(Icons.favorite_border),
            isFullWidth: true,
            onPressed: _press,
          ),
        ]),
        group('Outlined', [
          TapformButton.outlined(
            label: 'Outlined',
            isFullWidth: true,
            onPressed: _press,
          ),
          TapformButton.outlined(
            label: 'Download',
            leadingIcon: const Icon(Icons.download),
            isFullWidth: true,
            onPressed: _press,
          ),
        ]),
        group('Icons at the edges', [
          TapformButton.primary(
            label: 'Next step',
            leadingIcon: const Icon(Icons.arrow_back),
            trailingIcon: const Icon(Icons.arrow_forward),
            isFullWidth: true,
            style: const TapformButtonStyle(
              iconPosition: TapformIconPosition.edges,
            ),
            onPressed: _press,
          ),
          TapformButton.outlined(
            label: 'Continue with email',
            leadingIcon: const Icon(Icons.mail_outline),
            isFullWidth: true,
            style: const TapformButtonStyle(
              iconPosition: TapformIconPosition.edges,
            ),
            onPressed: _press,
          ),
          TapformButton.tonal(
            label: 'Notifications',
            leadingIcon: const Icon(Icons.notifications_none),
            trailingIcon: const Icon(Icons.chevron_right),
            isFullWidth: true,
            style: const TapformButtonStyle(
              iconPosition: TapformIconPosition.edges,
              textAlign: TextAlign.start,
            ),
            onPressed: _press,
          ),
        ]),
        group('Text', [
          TapformButton.text(
            label: 'Text',
            isFullWidth: true,
            onPressed: _press,
          ),
        ]),
        group('Fonts', [
          Text(
            'Set textStyle.fontFamily. The family must be bundled in the '
            "app's pubspec.yaml or installed on the device.",
            style: theme.textTheme.bodySmall,
          ),
          for (final (name, label) in [
            ('System', 'System font (from the theme)'),
            ('Serif', "fontFamily: 'serif'"),
            ('Mono', "fontFamily: 'monospace'"),
          ])
            TapformButton.outlined(
              label: label,
              isFullWidth: true,
              style: TapformButtonStyle(textStyle: demoFonts[name]!.textStyle),
              onPressed: _press,
            ),
          TapformButton.primary(
            label: 'Bold serif, wide spacing',
            isFullWidth: true,
            style: TapformButtonStyle(
              textStyle: demoFonts['Serif']!.textStyle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
            ),
            onPressed: _press,
          ),
        ]),
        group('Pill', [
          TapformButton.pill(
            label: 'Primary pill',
            isFullWidth: true,
            onPressed: _press,
          ),
          TapformButton.pill(
            label: 'Tonal pill',
            variant: TapformButtonVariant.tonal,
            isFullWidth: true,
            onPressed: _press,
          ),
          TapformButton.pill(
            label: 'Outlined pill',
            variant: TapformButtonVariant.outlined,
            isFullWidth: true,
            onPressed: _press,
          ),
        ]),
        group('Gradient', [
          TapformButton.gradient(
            label: 'Gradient',
            isFullWidth: true,
            onPressed: _press,
          ),
          TapformButton.gradient(
            label: 'Animated gradient',
            animateGradient: true,
            isFullWidth: true,
            onPressed: _press,
          ),
        ]),
        group('Icon', [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (variant, icon, label) in [
                (TapformButtonVariant.primary, Icons.add, 'Add'),
                (TapformButtonVariant.tonal, Icons.edit, 'Edit'),
                (TapformButtonVariant.outlined, Icons.share, 'Share'),
                (TapformButtonVariant.text, Icons.more_horiz, 'More'),
              ])
                TapformButton.icon(
                  icon: Icon(icon),
                  semanticLabel: label,
                  tooltip: label,
                  variant: variant,
                  onPressed: _press,
                ),
            ],
          ),
        ]),
        group('Quantity stepper', [
          Row(
            children: [
              Expanded(
                child: Text('Quantity', style: theme.textTheme.bodyLarge),
              ),
              TapformQuantityStepper(
                value: _quantity,
                max: 10,
                onChanged: (v) => setState(() => _quantity = v),
              ),
            ],
          ),
        ]),
        group('Loading', [
          const TapformButton.loading(
            isLoading: true,
            label: 'Loading',
            isFullWidth: true,
            onPressed: null,
          ),
          const TapformButton.loading(
            isLoading: true,
            label: 'Saving',
            loadingText: 'Saving',
            variant: TapformButtonVariant.outlined,
            isFullWidth: true,
            onPressed: null,
          ),
          TapformButton(
            label: 'Save (async, succeeds)',
            isFullWidth: true,
            onPressed: _enabled ? _succeed : null,
          ),
          TapformButton.outlined(
            label: 'Submit (async, fails)',
            isFullWidth: true,
            onPressed: _enabled ? _fail : null,
            onError: (error, _) => _snack('Error: $error'),
          ),
        ]),
        group('Liquid glass', [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2FB8D4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TapformButton.glass(
                  label: 'Glass',
                  isFullWidth: true,
                  onPressed: _press,
                ),
                const SizedBox(height: 12),
                TapformButton.pill(
                  label: 'Glass pill',
                  variant: TapformButtonVariant.glass,
                  isFullWidth: true,
                  onPressed: _press,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: [
                    TapformButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      semanticLabel: 'Play',
                      variant: TapformButtonVariant.glass,
                      onPressed: _press,
                    ),
                    TapformButton.icon(
                      icon: const Icon(Icons.pause),
                      semanticLabel: 'Pause',
                      variant: TapformButtonVariant.glass,
                      onPressed: _press,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ]),
        if (danger)
          group('Custom variant', [
            TapformButton(
              label: 'Delete',
              customVariant: 'danger',
              leadingIcon: const Icon(Icons.delete),
              isFullWidth: true,
              onPressed: _press,
            ),
          ]),
      ],
    );
  }
}

/// A colourful backdrop that shows off the glass blur.
class _GlassBackdrop extends LinearGradient {
  const _GlassBackdrop()
      : super(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [
            Color(0xFFFF8A65),
            Color(0xFFBA68C8),
            Color(0xFF4FC3F7),
            Color(0xFF81C784),
          ],
          stops: const [0, 0.35, 0.7, 1],
        );
}
