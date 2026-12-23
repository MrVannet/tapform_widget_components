import 'package:flutter/painting.dart';

import 'tapform_style_format_exception.dart';

/// Reads typed, bounded values from a JSON object while tracking the path of
/// each value for error messages.
///
/// Internal to the package. Every read validates type and range and throws
/// [TapformStyleFormatException] on the first problem.
class JsonReader {
  JsonReader._(this._json, this.path);

  /// Wraps [json], which must be a JSON object, located at [path].
  factory JsonReader.root(Object? json, [String path = r'$']) =>
      JsonReader._(_asObject(json, path), path);

  final Map<String, Object?> _json;

  /// JSON path of this object.
  final String path;

  /// Path of [key] within this object.
  String pathOf(String key) => '$path.$key';

  /// Keys present in this object.
  Iterable<String> get keys => _json.keys;

  /// Whether [key] is present and holds a number.
  bool isNumber(String key) => _json[key] is num;

  /// Throws if this object contains a key that is not in [allowed].
  void checkKeys(Set<String> allowed) {
    for (final key in _json.keys) {
      if (!allowed.contains(key)) {
        throw TapformStyleFormatException(pathOf(key), 'unknown key "$key"');
      }
    }
  }

  /// Reads a nested object, or returns null when [key] is absent.
  JsonReader? object(String key) {
    if (!_json.containsKey(key)) return null;
    return JsonReader._(_asObject(_json[key], pathOf(key)), pathOf(key));
  }

  /// Reads a finite number in `[min, max]`, or null when [key] is absent.
  double? number(String key, {required double min, required double max}) {
    if (!_json.containsKey(key)) return null;
    return _readNumber(_json[key], pathOf(key), min: min, max: max);
  }

  /// Reads an integer in `[min, max]`, or null when [key] is absent.
  int? integer(String key, {required int min, required int max}) {
    if (!_json.containsKey(key)) return null;
    final value = _json[key];
    if (value is! int) {
      throw TapformStyleFormatException(pathOf(key), 'expected an integer');
    }
    if (value < min || value > max) {
      throw TapformStyleFormatException(
        pathOf(key),
        'expected a value between $min and $max, got $value',
      );
    }
    return value;
  }

  /// Reads a boolean, or null when [key] is absent.
  bool? boolean(String key) {
    if (!_json.containsKey(key)) return null;
    final value = _json[key];
    if (value is! bool) {
      throw TapformStyleFormatException(pathOf(key), 'expected true or false');
    }
    return value;
  }

  /// Reads a string of at most [maxLength] characters, or null when absent.
  String? string(String key, {required int maxLength}) {
    if (!_json.containsKey(key)) return null;
    final value = _json[key];
    if (value is! String) {
      throw TapformStyleFormatException(pathOf(key), 'expected a string');
    }
    if (value.length > maxLength) {
      throw TapformStyleFormatException(
        pathOf(key),
        'expected at most $maxLength characters',
      );
    }
    return value;
  }

  /// Reads one of the names in [values], or null when [key] is absent.
  T? choice<T>(String key, Map<String, T> values) {
    if (!_json.containsKey(key)) return null;
    final value = _json[key];
    if (value is! String || !values.containsKey(value)) {
      throw TapformStyleFormatException(
        pathOf(key),
        'expected one of ${values.keys.join(', ')}',
      );
    }
    return values[value];
  }

  /// Reads a `#RGB`, `#RRGGBB` or `#AARRGGBB` colour, or null when absent.
  Color? color(String key) {
    if (!_json.containsKey(key)) return null;
    final value = _json[key];
    final match = value is String ? _colorPattern.firstMatch(value) : null;
    if (match == null) {
      throw TapformStyleFormatException(
        pathOf(key),
        'expected a colour as #RGB, #RRGGBB or #AARRGGBB',
      );
    }
    var hex = match.group(1)!;
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  /// Reads padding as a number (all sides), `{horizontal, vertical}` or
  /// `{left, top, right, bottom}`, or null when absent.
  EdgeInsets? edgeInsets(String key, {required double max}) {
    if (!_json.containsKey(key)) return null;
    final value = _json[key];
    final keyPath = pathOf(key);
    if (value is num) {
      return EdgeInsets.all(_readNumber(value, keyPath, min: 0, max: max));
    }
    final reader = JsonReader._(_asObject(value, keyPath), keyPath);
    const symmetric = {'horizontal', 'vertical'};
    const sides = {'left', 'top', 'right', 'bottom'};
    final usesSymmetric = reader.keys.any(symmetric.contains);
    final usesSides = reader.keys.any(sides.contains);
    if (usesSymmetric && usesSides) {
      throw TapformStyleFormatException(
        keyPath,
        'use either horizontal/vertical or left/top/right/bottom, not both',
      );
    }
    if (usesSymmetric) {
      reader.checkKeys(symmetric);
      return EdgeInsets.symmetric(
        horizontal: reader.number('horizontal', min: 0, max: max) ?? 0,
        vertical: reader.number('vertical', min: 0, max: max) ?? 0,
      );
    }
    reader.checkKeys(sides);
    return EdgeInsets.fromLTRB(
      reader.number('left', min: 0, max: max) ?? 0,
      reader.number('top', min: 0, max: max) ?? 0,
      reader.number('right', min: 0, max: max) ?? 0,
      reader.number('bottom', min: 0, max: max) ?? 0,
    );
  }

  /// Reads a text style subset, or null when absent.
  TextStyle? textStyle(String key) {
    final reader = object(key);
    if (reader == null) return null;
    reader.checkKeys(
      const {'fontSize', 'fontWeight', 'letterSpacing', 'fontFamily', 'color'},
    );
    final weight = reader.integer('fontWeight', min: 100, max: 900);
    if (weight != null && weight % 100 != 0) {
      throw TapformStyleFormatException(
        reader.pathOf('fontWeight'),
        'expected a multiple of 100',
      );
    }
    return TextStyle(
      fontSize: reader.number('fontSize', min: 1, max: 200),
      fontWeight: weight == null ? null : FontWeight.values[weight ~/ 100 - 1],
      letterSpacing: reader.number('letterSpacing', min: -100, max: 100),
      fontFamily: reader.string('fontFamily', maxLength: 100),
      color: reader.color('color'),
    );
  }

  static final RegExp _colorPattern = RegExp(
    r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$',
  );

  static Map<String, Object?> _asObject(Object? value, String path) {
    if (value is Map<String, Object?>) return value;
    if (value is Map && value.keys.every((k) => k is String)) {
      return value.cast<String, Object?>();
    }
    throw TapformStyleFormatException(path, 'expected a JSON object');
  }

  static double _readNumber(
    Object? value,
    String path, {
    required double min,
    required double max,
  }) {
    if (value is! num) {
      throw TapformStyleFormatException(path, 'expected a number');
    }
    if (!value.isFinite) {
      throw TapformStyleFormatException(path, 'expected a finite number');
    }
    if (value < min || value > max) {
      throw TapformStyleFormatException(
        path,
        'expected a value between $min and $max, got $value',
      );
    }
    return value.toDouble();
  }
}

/// Encodes [color] as `#AARRGGBB` (8-bit sRGB components).
///
/// Uses the component accessors rather than `toARGB32`, which is not
/// available on the oldest supported Flutter version (3.27).
String colorToJson(Color color) {
  String hex(double component) => (component * 255.0)
      .round()
      .clamp(0, 255)
      .toRadixString(16)
      .padLeft(2, '0')
      .toUpperCase();
  return '#${hex(color.a)}${hex(color.r)}${hex(color.g)}${hex(color.b)}';
}

/// Encodes [insets] as a `{left, top, right, bottom}` object.
Map<String, Object?> edgeInsetsToJson(EdgeInsets insets) => {
      'left': insets.left,
      'top': insets.top,
      'right': insets.right,
      'bottom': insets.bottom,
    };

/// Encodes the JSON-representable subset of [style].
Map<String, Object?> textStyleToJson(TextStyle style) => {
      if (style.fontSize != null) 'fontSize': style.fontSize,
      if (style.fontWeight != null) 'fontWeight': _fontWeightToJson(style),
      if (style.letterSpacing != null) 'letterSpacing': style.letterSpacing,
      if (style.fontFamily != null) 'fontFamily': style.fontFamily,
      if (style.color != null) 'color': colorToJson(style.color!),
    };

int _fontWeightToJson(TextStyle style) {
  final index = FontWeight.values.indexOf(style.fontWeight!);
  if (index == -1) {
    throw UnsupportedError(
      'fontWeight ${style.fontWeight} cannot be encoded; '
      'only FontWeight.w100 to FontWeight.w900 are supported in JSON',
    );
  }
  return (index + 1) * 100;
}
