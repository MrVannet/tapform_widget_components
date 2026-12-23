import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../main.dart';
import 'section.dart';

const _sampleJson = '''{
  "version": 1,
  "animationDurationMs": 200,
  "button": {
    "style": {
      "shape": "squircle",
      "borderRadius": 10,
      "textStyle": { "fontWeight": 700, "letterSpacing": 0.5 }
    },
    "variants": {
      "primary": { "backgroundColor": "#00695C", "foregroundColor": "#FFFFFF" },
      "outlined": { "borderColor": "#00695C", "borderWidth": 2 },
      "glass": { "glass": { "blurSigma": 18, "opacity": 0.35 } }
    },
    "customVariants": {
      "danger": { "backgroundColor": "#B3261E", "foregroundColor": "#FFFFFF" }
    },
    "motion": { "pressScale": 0.94, "durationMs": 180 }
  },
  "textField": {
    "variant": "outlined",
    "size": "medium",
    "style": {
      "borderRadius": 4,
      "focusedBorderColor": "#00695C",
      "states": { "error": { "borderWidth": 2 } }
    },
    "variants": {
      "filled": { "backgroundColor": "#E0F2F1" }
    },
    "motion": { "enableErrorShake": true, "durationMs": 180 }
  }
}''';

/// Applies a components theme from JSON and shows parse errors.
class JsonPage extends StatefulWidget {
  /// Creates the JSON page.
  const JsonPage({super.key, required this.settings, required this.onChanged});

  /// Current style settings.
  final StyleSettings settings;

  /// Called with new style settings.
  final ValueChanged<StyleSettings> onChanged;

  @override
  State<JsonPage> createState() => _JsonPageState();
}

class _JsonPageState extends State<JsonPage> {
  final _controller = TextEditingController(text: _sampleJson);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    try {
      final decoded = jsonDecode(_controller.text);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('The document must be a JSON object');
      }
      final theme = TapformComponentsTheme.fromJson(decoded);
      setState(() => _error = null);
      widget.onChanged(widget.settings.copyWith(jsonTheme: theme));
    } on TapformStyleFormatException catch (e) {
      setState(() => _error = '${e.path}: ${e.message}');
    } on FormatException catch (e) {
      setState(() => _error = 'Invalid JSON: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.settings.jsonTheme != null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Section(
          title: 'Theme from JSON',
          children: [
            const Text(
              'Edit the document and apply it. Parsing is strict: unknown '
              'keys, wrong types and out-of-range values are rejected with '
              'the JSON path, and nothing is applied.',
            ),
            const SizedBox(height: 12),
            TapformTextField(
              type: TapformTextFieldType.multiline,
              controller: _controller,
              label: 'Theme JSON',
              errorText: _error,
              errorMaxLines: 4,
              minLines: 12,
              autofillHints: const [],
              style: const TapformTextFieldStyle(
                textStyle: TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TapformButton(
                  label: 'Apply',
                  leadingIcon: const Icon(Icons.check),
                  onPressed: _apply,
                ),
                TapformButton(
                  label: 'Reset to controls',
                  variant: TapformButtonVariant.outlined,
                  onPressed: active
                      ? () => widget.onChanged(
                            widget.settings.copyWith(clearJsonTheme: true),
                          )
                      : null,
                ),
                TapformButton(
                  label: 'Try an invalid colour',
                  variant: TapformButtonVariant.text,
                  onPressed: () {
                    _controller.text = _sampleJson.replaceFirst(
                      '#B3261E',
                      '#GG0000',
                    );
                    _apply();
                  },
                ),
              ],
            ),
          ],
        ),
        Section(
          title: 'Preview',
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TapformButton(label: 'Primary', onPressed: () {}),
                TapformButton(
                  label: 'Outlined',
                  variant: TapformButtonVariant.outlined,
                  onPressed: () {},
                ),
                if (!active ||
                    (widget.settings.jsonTheme!.button?.customVariants
                            .containsKey('danger') ??
                        false))
                  TapformButton(
                    label: 'Danger',
                    customVariant: 'danger',
                    onPressed: () {},
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const TapformTextField(label: 'Preview field'),
          ],
        ),
      ],
    );
  }
}
