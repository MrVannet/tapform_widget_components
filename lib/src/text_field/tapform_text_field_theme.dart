import 'package:flutter/foundation.dart';

import '../config/json_reader.dart';
import 'tapform_text_field_motion.dart';
import 'tapform_text_field_style.dart';
import 'tapform_text_field_types.dart';

/// Theme settings for every field below a `TapformComponentsTheme`:
/// `TapformTextField` and the specialised fields (`TapformDateField`,
/// `TapformDropdownField`, `TapformOtpField` and the others).
///
/// A field resolves its style per property, with later layers winning:
///
/// 1. the package defaults for the field's variant and size;
/// 2. the app's `InputDecorationTheme` (text styles, content padding and
///    fill colour, when set);
/// 3. [style];
/// 4. [sizes] for the field's size;
/// 5. [variants] for the field's variant;
/// 6. the field's own `style`;
/// 7. the field's own parameters.
///
/// Values for a specific state win over base values from any layer; see
/// `TapformTextFieldStyle`. [motion] is resolved the same way, with the
/// field's own motion settings winning.
///
/// The maps passed to the constructor must not be modified afterwards.
@immutable
class TapformTextFieldThemeData {
  /// Creates text field theme settings.
  const TapformTextFieldThemeData({
    this.variant,
    this.size,
    this.style,
    this.sizes = const {},
    this.variants = const {},
    this.motion,
  });

  /// Parses text field theme settings from a decoded JSON object.
  ///
  /// ```json
  /// {
  ///   "variant": "filled",
  ///   "size": "large",
  ///   "style": { "shape": "largeRounded", "errorColor": "#B3261E" },
  ///   "sizes": { "small": { "minHeight": 36 } },
  ///   "variants": { "glass": { "glass": { "blurSigma": 20 } } },
  ///   "motion": { "enableErrorShake": false }
  /// }
  /// ```
  ///
  /// Size and variant keys are the enum names. Style objects follow
  /// `TapformTextFieldStyle.fromJson` and `motion` follows
  /// `TapformTextFieldMotion.fromJson`.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformTextFieldThemeData.fromJson(Map<String, Object?> json) =>
      parseTextFieldTheme(JsonReader.root(json));

  /// The variant of fields that do not set one. Defaults to
  /// [TapformTextFieldVariant.outlined].
  final TapformTextFieldVariant? variant;

  /// The size of fields that do not set one. Defaults to
  /// [TapformTextFieldSize.medium].
  final TapformTextFieldSize? size;

  /// Base style for every field.
  final TapformTextFieldStyle? style;

  /// Styles applied per size, over [style].
  final Map<TapformTextFieldSize, TapformTextFieldStyle> sizes;

  /// Styles applied per variant, over [sizes].
  final Map<TapformTextFieldVariant, TapformTextFieldStyle> variants;

  /// Motion settings for every field.
  final TapformTextFieldMotion? motion;

  /// Returns a copy with the given properties replaced.
  TapformTextFieldThemeData copyWith({
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldStyle? style,
    Map<TapformTextFieldSize, TapformTextFieldStyle>? sizes,
    Map<TapformTextFieldVariant, TapformTextFieldStyle>? variants,
    TapformTextFieldMotion? motion,
  }) {
    return TapformTextFieldThemeData(
      variant: variant ?? this.variant,
      size: size ?? this.size,
      style: style ?? this.style,
      sizes: sizes ?? this.sizes,
      variants: variants ?? this.variants,
      motion: motion ?? this.motion,
    );
  }

  /// Interpolates two text field themes, for animated theme changes. Map
  /// entries present on one side only, and enums, switch at `t = 0.5`.
  static TapformTextFieldThemeData? lerp(
    TapformTextFieldThemeData? a,
    TapformTextFieldThemeData? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformTextFieldThemeData(
      variant: t < 0.5 ? a.variant : b.variant,
      size: t < 0.5 ? a.size : b.size,
      style: TapformTextFieldStyle.lerp(a.style, b.style, t),
      sizes: _lerpStyleMap(a.sizes, b.sizes, t),
      variants: _lerpStyleMap(a.variants, b.variants, t),
      motion: TapformTextFieldMotion.lerp(a.motion, b.motion, t),
    );
  }

  /// Encodes these settings as JSON accepted by
  /// [TapformTextFieldThemeData.fromJson]. Dart-only style properties are
  /// omitted; see `TapformTextFieldStyle.toJson`.
  Map<String, Object?> toJson() => {
        if (variant != null) 'variant': variant!.name,
        if (size != null) 'size': size!.name,
        if (style != null) 'style': style!.toJson(),
        if (sizes.isNotEmpty)
          'sizes': {
            for (final e in sizes.entries) e.key.name: e.value.toJson(),
          },
        if (variants.isNotEmpty)
          'variants': {
            for (final e in variants.entries) e.key.name: e.value.toJson(),
          },
        if (motion != null) 'motion': motion!.toJson(),
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformTextFieldThemeData &&
        other.variant == variant &&
        other.size == size &&
        other.style == style &&
        mapEquals(other.sizes, sizes) &&
        mapEquals(other.variants, variants) &&
        other.motion == motion;
  }

  @override
  int get hashCode => Object.hash(
        variant,
        size,
        style,
        _hashMap(sizes),
        _hashMap(variants),
        motion,
      );
}

int _hashMap<K, V>(Map<K, V> map) => Object.hashAllUnordered(
      map.entries.map((e) => Object.hash(e.key, e.value)),
    );

Map<K, TapformTextFieldStyle> _lerpStyleMap<K>(
  Map<K, TapformTextFieldStyle> a,
  Map<K, TapformTextFieldStyle> b,
  double t,
) {
  if (identical(a, b)) return a;
  final result = <K, TapformTextFieldStyle>{};
  for (final key in {...a.keys, ...b.keys}) {
    final value = TapformTextFieldStyle.lerp(a[key], b[key], t);
    if (value != null) result[key] = value;
  }
  return Map.unmodifiable(result);
}

/// Parses [TapformTextFieldThemeData] from [reader]. Internal.
TapformTextFieldThemeData parseTextFieldTheme(JsonReader reader) {
  reader.checkKeys(const {
    'variant',
    'size',
    'style',
    'sizes',
    'variants',
    'motion',
  });
  final style = reader.object('style');
  final motion = reader.object('motion');
  return TapformTextFieldThemeData(
    variant:
        reader.choice('variant', TapformTextFieldVariant.values.asNameMap()),
    size: reader.choice('size', TapformTextFieldSize.values.asNameMap()),
    style: style == null ? null : parseTextFieldStyle(style),
    sizes: _parseEnumStyles(
      reader.object('sizes'),
      TapformTextFieldSize.values.asNameMap(),
    ),
    variants: _parseEnumStyles(
      reader.object('variants'),
      TapformTextFieldVariant.values.asNameMap(),
    ),
    motion: motion == null ? null : parseTextFieldMotion(motion),
  );
}

Map<K, TapformTextFieldStyle> _parseEnumStyles<K>(
  JsonReader? reader,
  Map<String, K> names,
) {
  if (reader == null) return const {};
  reader.checkKeys(names.keys.toSet());
  return Map.unmodifiable({
    for (final key in reader.keys)
      names[key] as K: parseTextFieldStyle(reader.object(key)!),
  });
}
