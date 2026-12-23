import 'package:flutter/foundation.dart';

import '../config/json_reader.dart';
import '../config/tapform_style_format_exception.dart';
import 'tapform_button_motion.dart';
import 'tapform_button_style.dart';
import 'tapform_button_types.dart';

/// Theme settings for every `TapformButton` and `TapformQuantityStepper`
/// below a `TapformComponentsTheme`.
///
/// A button resolves its style per property, with later layers winning:
///
/// 1. the package's size defaults for the button's `TapformButtonSize`;
/// 2. [style];
/// 3. [sizes] for the button's size;
/// 4. [variants] for the button's appearance;
/// 5. [customVariants] for the button's `customVariant` name;
/// 6. the shape, gradient and glass arguments of the button's constructor;
/// 7. the button's own `style`.
///
/// Properties that are still `null` fall back to the app's Material button
/// theme and the `ColorScheme`. [motion] is resolved the same way, with the
/// button's own `motion` winning.
///
/// The maps passed to the constructor must not be modified afterwards.
@immutable
class TapformButtonThemeData {
  /// Creates button theme settings.
  const TapformButtonThemeData({
    this.style,
    this.sizes = const {},
    this.variants = const {},
    this.customVariants = const {},
    this.motion,
  });

  /// Parses button theme settings from a decoded JSON object.
  ///
  /// ```json
  /// {
  ///   "style": { "shape": "squircle", "borderRadius": 14 },
  ///   "sizes": { "large": { "minHeight": 60 } },
  ///   "variants": { "primary": { "backgroundColor": "#1565C0" } },
  ///   "customVariants": { "danger": { "backgroundColor": "#B3261E" } },
  ///   "motion": { "pressScale": 0.95, "enableHapticFeedback": true }
  /// }
  /// ```
  ///
  /// Size and variant keys are the enum names. Custom variant names match
  /// `^[A-Za-z][A-Za-z0-9_-]{0,63}$`, with at most 64 entries. Style objects
  /// follow `TapformButtonStyle.fromJson` and `motion` follows
  /// `TapformButtonMotion.fromJson`.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformButtonThemeData.fromJson(Map<String, Object?> json) =>
      parseButtonTheme(JsonReader.root(json));

  /// Base style for every button.
  final TapformButtonStyle? style;

  /// Styles applied per button size, over [style].
  final Map<TapformButtonSize, TapformButtonStyle> sizes;

  /// Styles applied per appearance, over [sizes].
  final Map<TapformButtonVariant, TapformButtonStyle> variants;

  /// Named styles selected with `TapformButton.customVariant`, applied over
  /// [variants].
  final Map<String, TapformButtonStyle> customVariants;

  /// Motion settings for every button.
  final TapformButtonMotion? motion;

  /// Returns a copy with the given properties replaced.
  TapformButtonThemeData copyWith({
    TapformButtonStyle? style,
    Map<TapformButtonSize, TapformButtonStyle>? sizes,
    Map<TapformButtonVariant, TapformButtonStyle>? variants,
    Map<String, TapformButtonStyle>? customVariants,
    TapformButtonMotion? motion,
  }) {
    return TapformButtonThemeData(
      style: style ?? this.style,
      sizes: sizes ?? this.sizes,
      variants: variants ?? this.variants,
      customVariants: customVariants ?? this.customVariants,
      motion: motion ?? this.motion,
    );
  }

  /// Interpolates two button themes, for animated theme changes. Map
  /// entries present on one side only switch at `t = 0.5`.
  static TapformButtonThemeData? lerp(
    TapformButtonThemeData? a,
    TapformButtonThemeData? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformButtonThemeData(
      style: TapformButtonStyle.lerp(a.style, b.style, t),
      sizes: _lerpStyleMap(a.sizes, b.sizes, t),
      variants: _lerpStyleMap(a.variants, b.variants, t),
      customVariants: _lerpStyleMap(a.customVariants, b.customVariants, t),
      motion: TapformButtonMotion.lerp(a.motion, b.motion, t),
    );
  }

  /// Encodes these settings as JSON accepted by
  /// [TapformButtonThemeData.fromJson]. Dart-only style properties are
  /// omitted; see `TapformButtonStyle.toJson`.
  Map<String, Object?> toJson() => {
        if (style != null) 'style': style!.toJson(),
        if (sizes.isNotEmpty)
          'sizes': {
            for (final e in sizes.entries) e.key.name: e.value.toJson()
          },
        if (variants.isNotEmpty)
          'variants': {
            for (final e in variants.entries) e.key.name: e.value.toJson(),
          },
        if (customVariants.isNotEmpty)
          'customVariants': {
            for (final e in customVariants.entries) e.key: e.value.toJson(),
          },
        if (motion != null) 'motion': motion!.toJson(),
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformButtonThemeData &&
        other.style == style &&
        mapEquals(other.sizes, sizes) &&
        mapEquals(other.variants, variants) &&
        mapEquals(other.customVariants, customVariants) &&
        other.motion == motion;
  }

  @override
  int get hashCode => Object.hash(
        style,
        _hashMap(sizes),
        _hashMap(variants),
        _hashMap(customVariants),
        motion,
      );
}

int _hashMap<K, V>(Map<K, V> map) => Object.hashAllUnordered(
    map.entries.map((e) => Object.hash(e.key, e.value)));

Map<K, TapformButtonStyle> _lerpStyleMap<K>(
  Map<K, TapformButtonStyle> a,
  Map<K, TapformButtonStyle> b,
  double t,
) {
  if (identical(a, b)) return a;
  final result = <K, TapformButtonStyle>{};
  for (final key in {...a.keys, ...b.keys}) {
    final value = TapformButtonStyle.lerp(a[key], b[key], t);
    if (value != null) result[key] = value;
  }
  return Map.unmodifiable(result);
}

final RegExp _variantNamePattern = RegExp(r'^[A-Za-z][A-Za-z0-9_-]{0,63}$');
const int _maxCustomVariants = 64;

/// Parses [TapformButtonThemeData] from [reader]. Internal.
TapformButtonThemeData parseButtonTheme(JsonReader reader) {
  reader.checkKeys(const {
    'style',
    'sizes',
    'variants',
    'customVariants',
    'motion',
  });
  final style = reader.object('style');
  final motion = reader.object('motion');
  return TapformButtonThemeData(
    style: style == null ? null : parseButtonStyle(style),
    sizes: _parseEnumStyles(
      reader.object('sizes'),
      TapformButtonSize.values.asNameMap(),
    ),
    variants: _parseEnumStyles(
      reader.object('variants'),
      TapformButtonVariant.values.asNameMap(),
    ),
    customVariants: _parseCustomVariants(reader.object('customVariants')),
    motion: motion == null ? null : parseButtonMotion(motion),
  );
}

Map<K, TapformButtonStyle> _parseEnumStyles<K>(
  JsonReader? reader,
  Map<String, K> names,
) {
  if (reader == null) return const {};
  reader.checkKeys(names.keys.toSet());
  return Map.unmodifiable({
    for (final key in reader.keys)
      names[key] as K: parseButtonStyle(reader.object(key)!),
  });
}

Map<String, TapformButtonStyle> _parseCustomVariants(JsonReader? reader) {
  if (reader == null) return const {};
  final keys = reader.keys.toList();
  if (keys.length > _maxCustomVariants) {
    throw TapformStyleFormatException(
      reader.path,
      'at most $_maxCustomVariants custom variants are allowed',
    );
  }
  for (final key in keys) {
    if (!_variantNamePattern.hasMatch(key)) {
      throw TapformStyleFormatException(
        reader.pathOf(key),
        'invalid variant name; expected letters, digits, "_" or "-", '
        'starting with a letter, at most 64 characters',
      );
    }
  }
  return Map.unmodifiable({
    for (final key in keys) key: parseButtonStyle(reader.object(key)!),
  });
}
