import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

Matcher throwsStyleError(String path, [String? messagePart]) => throwsA(
      isA<TapformStyleFormatException>()
          .having((e) => e.path, 'path', path)
          .having(
            (e) => e.message,
            'message',
            messagePart == null ? anything : contains(messagePart),
          ),
    );

void main() {
  const fullJson = '''
  {
    "version": 1,
    "animationDurationMs": 200,
    "animationCurve": "fastOutSlowIn",
    "button": {
      "style": {
        "borderRadius": 12,
        "shape": "squircle",
        "padding": {"horizontal": 20, "vertical": 10},
        "textStyle": {"fontSize": 15, "fontWeight": 600, "letterSpacing": 0.5,
                      "fontFamily": "Roboto", "color": "#123"},
        "alignment": "start",
        "textAlign": "end",
        "tapTargetSize": "shrinkWrap",
        "backgroundOpacity": 0.5,
        "glass": {"blurSigma": 20, "opacity": 0.4, "tint": "#FFF",
                  "useFallback": true}
      },
      "sizes": {"large": {"minHeight": 60}},
      "variants": {"primary": {"backgroundColor": "#1565C0"},
                   "glass": {"iconSize": 30}},
      "customVariants": {
        "danger": {"backgroundColor": "#B3261E", "foregroundColor": "#FFFFFF",
                   "borderColor": "#80FF0000", "borderWidth": 2}
      },
      "motion": {"durationMs": 180, "curve": "easeOutCubic",
                 "pressScale": 0.95, "enableAnimation": true,
                 "enableHapticFeedback": true}
    },
    "textField": {"variant": "underline", "size": "large",
                  "style": {"borderRadius": 8, "backgroundColor": "#F5F5F5",
                            "contentPadding": 12},
                  "variants": {"filled": {"borderWidth": 0}},
                  "motion": {"enableErrorShake": false}}
  }
  ''';

  group('TapformComponentsTheme.fromJson', () {
    test('parses a full document', () {
      final theme = TapformComponentsTheme.fromJson(
        jsonDecode(fullJson) as Map<String, Object?>,
      );
      expect(theme.animationDuration, const Duration(milliseconds: 200));
      expect(theme.animationCurve, Curves.fastOutSlowIn);
      final button = theme.button!;
      final style = button.style!;
      expect(style.borderRadius, 12);
      expect(style.shape, TapformButtonShape.squircle);
      expect(
        style.padding,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      );
      final text = style.textStyle!;
      expect(text.fontSize, 15);
      expect(text.fontWeight, FontWeight.w600);
      expect(text.color, const Color(0xFF112233));
      expect(style.alignment, AlignmentDirectional.centerStart);
      expect(style.textAlign, TextAlign.end);
      expect(style.tapTargetSize, MaterialTapTargetSize.shrinkWrap);
      expect(style.backgroundOpacity, 0.5);
      expect(style.glass!.blurSigma, 20);
      expect(style.glass!.tint, const Color(0xFFFFFFFF));
      expect(style.glass!.useFallback, isTrue);
      expect(button.sizes[TapformButtonSize.large]!.minHeight, 60);
      expect(
        button.variants[TapformButtonVariant.primary]!.backgroundColor,
        const Color(0xFF1565C0),
      );
      expect(button.variants[TapformButtonVariant.glass]!.iconSize, 30);
      expect(button.motion!.duration, const Duration(milliseconds: 180));
      expect(button.motion!.curve, Curves.easeOutCubic);
      expect(button.motion!.pressScale, 0.95);
      expect(button.motion!.enableHapticFeedback, isTrue);
      final danger = button.customVariants['danger']!;
      expect(danger.borderColor, const Color(0x80FF0000));
      expect(danger.borderWidth, 2);
      final textField = theme.textField!;
      expect(textField.variant, TapformTextFieldVariant.underline);
      expect(textField.size, TapformTextFieldSize.large);
      expect(textField.style!.borderRadius, BorderRadius.circular(8));
      expect(textField.style!.backgroundColor, const Color(0xFFF5F5F5));
      expect(textField.style!.contentPadding, const EdgeInsets.all(12));
      expect(
        textField.variants[TapformTextFieldVariant.filled]!.borderWidth,
        0,
      );
      expect(textField.motion!.enableErrorShake, isFalse);
    });

    test('equals the equivalent Dart theme and round-trips', () {
      final parsed = TapformComponentsTheme.fromJson(
        jsonDecode(fullJson) as Map<String, Object?>,
      );
      final reparsed = TapformComponentsTheme.fromJson(
        jsonDecode(jsonEncode(parsed.toJson())) as Map<String, Object?>,
      );
      expect(reparsed, parsed);

      final dart = const TapformComponentsTheme(
        button: TapformButtonThemeData(
          customVariants: {
            'danger': TapformButtonStyle(backgroundColor: Color(0xFFB3261E)),
          },
        ),
      );
      expect(
        TapformComponentsTheme.fromJson({
          'button': {
            'customVariants': {
              'danger': {'backgroundColor': '#B3261E'},
            },
          },
        }),
        dart,
      );
    });

    test('accepts an empty document', () {
      expect(
          TapformComponentsTheme.fromJson({}), const TapformComponentsTheme());
    });

    test('padding accepts all three forms', () {
      EdgeInsets? pad(Object value) =>
          TapformButtonStyle.fromJson({'padding': value}).padding;
      expect(pad(8), const EdgeInsets.all(8));
      expect(pad({'vertical': 4}), const EdgeInsets.symmetric(vertical: 4));
      expect(
        pad({'left': 1, 'top': 2, 'right': 3, 'bottom': 4}),
        const EdgeInsets.fromLTRB(1, 2, 3, 4),
      );
    });

    test('colours accept 3, 6 and 8 hex digits, case-insensitively', () {
      Color? color(String value) =>
          TapformButtonStyle.fromJson({'backgroundColor': value})
              .backgroundColor;
      expect(color('#fff'), const Color(0xFFFFFFFF));
      expect(color('#00ff00'), const Color(0xFF00FF00));
      expect(color('#8000Ff00'), const Color(0x8000FF00));
    });

    test('boundary values are accepted', () {
      final style = TapformButtonStyle.fromJson({
        'borderWidth': 0,
        'borderRadius': 1000,
        'iconSize': 1,
        'elevation': 100,
      });
      expect(style.borderRadius, 1000);
    });
  });

  group('errors', () {
    void parse(Object json) =>
        TapformComponentsTheme.fromJson(json as Map<String, Object?>);

    test('unknown keys, including code-like keys, are rejected', () {
      expect(() => parse({'colour': '#fff'}), throwsStyleError(r'$.colour'));
      expect(
        () => parse({
          'button': {
            'style': {'onPressed': 'deleteEverything()'},
          },
        }),
        throwsStyleError(r'$.button.style.onPressed', 'unknown key'),
      );
    });

    test('wrong types are rejected', () {
      expect(
        () => parse({
          'button': {
            'style': {'borderRadius': '12'},
          },
        }),
        throwsStyleError(r'$.button.style.borderRadius', 'expected a number'),
      );
      expect(
        () => parse({
          'button': {
            'style': {'borderRadius': true},
          },
        }),
        throwsStyleError(r'$.button.style.borderRadius'),
      );
      expect(
        () => parse({'button': 5}),
        throwsStyleError(r'$.button', 'expected a JSON object'),
      );
      expect(
        () => parse({'animationDurationMs': 1.5}),
        throwsStyleError(r'$.animationDurationMs', 'integer'),
      );
    });

    test('non-finite and out-of-range numbers are rejected', () {
      expect(
        () => parse({
          'button': {
            'style': {'borderRadius': double.nan},
          },
        }),
        throwsStyleError(r'$.button.style.borderRadius', 'finite'),
      );
      expect(
        () => parse({
          'button': {
            'style': {'borderRadius': double.infinity},
          },
        }),
        throwsStyleError(r'$.button.style.borderRadius', 'finite'),
      );
      expect(
        () => parse({
          'button': {
            'style': {'borderRadius': -1},
          },
        }),
        throwsStyleError(r'$.button.style.borderRadius', 'between'),
      );
      expect(
        () => parse({
          'button': {
            'style': {'iconSize': 0},
          },
        }),
        throwsStyleError(r'$.button.style.iconSize'),
      );
      expect(
        () => parse({'animationDurationMs': 2001}),
        throwsStyleError(r'$.animationDurationMs'),
      );
    });

    test('invalid colours are rejected', () {
      for (final value in ['#GG0000', 'FF0000', '#12345', 'red', '#1234']) {
        expect(
          () => parse({
            'button': {
              'customVariants': {
                'danger': {'backgroundColor': value},
              },
            },
          }),
          throwsStyleError(
            r'$.button.customVariants.danger.backgroundColor',
            'colour',
          ),
          reason: value,
        );
      }
    });

    test('invalid enum values and names are rejected', () {
      expect(
        () => parse({'animationCurve': 'bounce'}),
        throwsStyleError(r'$.animationCurve', 'expected one of'),
      );
      expect(
        () => parse({
          'button': {
            'sizes': {'huge': {}},
          },
        }),
        throwsStyleError(r'$.button.sizes.huge'),
      );
      expect(
        () => parse({
          'button': {
            'variants': {'filled': {}},
          },
        }),
        throwsStyleError(r'$.button.variants.filled'),
      );
      expect(
        () => parse({
          'button': {
            'style': {'shape': 'hexagon'},
          },
        }),
        throwsStyleError(r'$.button.style.shape', 'expected one of'),
      );
      expect(
        () => parse({
          'button': {
            'motion': {'enableAnimation': 'yes'},
          },
        }),
        throwsStyleError(r'$.button.motion.enableAnimation', 'true or false'),
      );
      expect(
        () => parse({
          'button': {
            'motion': {'pressScale': 0.2},
          },
        }),
        throwsStyleError(r'$.button.motion.pressScale', 'between'),
      );
      expect(
        () => parse({
          'button': {
            'style': {
              'glass': {'blurSigma': 51},
            },
          },
        }),
        throwsStyleError(r'$.button.style.glass.blurSigma', 'between'),
      );
      expect(
        () => parse({
          'textField': {'variant': 'dashed'},
        }),
        throwsStyleError(r'$.textField.variant'),
      );
      expect(
        () => parse({
          'textField': {
            'style': {
              'states': {'pressed': {}},
            },
          },
        }),
        throwsStyleError(r'$.textField.style.states.pressed', 'unknown key'),
      );
      expect(
        () => parse({
          'button': {
            'customVariants': {'1bad': {}},
          },
        }),
        throwsStyleError(r'$.button.customVariants.1bad', 'variant name'),
      );
      expect(
        () => parse({
          'button': {
            'style': {
              'textStyle': {'fontWeight': 450},
            },
          },
        }),
        throwsStyleError(
            r'$.button.style.textStyle.fontWeight', 'multiple of 100'),
      );
    });

    test('over-long strings and non-string-keyed maps are rejected', () {
      expect(
        () => parse({
          'button': {
            'style': {
              'textStyle': {'fontFamily': 'x' * 101},
            },
          },
        }),
        throwsStyleError(r'$.button.style.textStyle.fontFamily', 'at most 100'),
      );
      expect(
        () => parse({
          'button': {1: 2},
        }),
        throwsStyleError(r'$.button', 'expected a JSON object'),
      );
    });

    test('too many custom variants are rejected', () {
      expect(
        () => parse({
          'button': {
            'customVariants': {for (var i = 0; i < 65; i++) 'v$i': {}},
          },
        }),
        throwsStyleError(r'$.button.customVariants', 'at most 64'),
      );
    });

    test('mixed padding forms are rejected', () {
      expect(
        () => parse({
          'button': {
            'style': {
              'padding': {'horizontal': 1, 'left': 2},
            },
          },
        }),
        throwsStyleError(r'$.button.style.padding', 'either'),
      );
    });

    test('unsupported version is rejected', () {
      expect(
        () => parse({'version': 2}),
        throwsStyleError(r'$.version', 'unsupported'),
      );
    });

    test('the exception is a FormatException with a readable toString', () {
      try {
        parse({'nope': 1});
        fail('expected an exception');
      } on FormatException catch (e) {
        expect(e.toString(),
            r'TapformStyleFormatException at $.nope: unknown key "nope"');
      }
    });
  });

  group('toJson', () {
    test('omits nulls and writes canonical forms', () {
      const style = TapformButtonStyle(
        backgroundColor: Color(0xFF00FF00),
        padding: EdgeInsets.all(2),
      );
      expect(style.toJson(), {
        'backgroundColor': '#FF00FF00',
        'padding': {'left': 2.0, 'top': 2.0, 'right': 2.0, 'bottom': 2.0},
      });
      expect(const TapformComponentsTheme().toJson(), {'version': 1});
    });

    test('throws for values JSON cannot represent', () {
      expect(
        () => const TapformComponentsTheme(animationCurve: Curves.bounceIn)
            .toJson(),
        throwsUnsupportedError,
      );
    });

    test('text field style round-trips', () {
      const style = TapformTextFieldStyle(
        shape: TapformTextFieldShape.pill,
        focusedBorderColor: Color(0xFF0000FF),
        labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w300),
      );
      expect(TapformTextFieldStyle.fromJson(style.toJson()), style);
    });
  });
}
