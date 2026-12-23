import 'package:flutter/animation.dart';

/// Curves that JSON styles can name. Internal.
const Map<String, Curve> namedCurves = {
  'linear': Curves.linear,
  'easeIn': Curves.easeIn,
  'easeOut': Curves.easeOut,
  'easeInOut': Curves.easeInOut,
  'easeOutCubic': Curves.easeOutCubic,
  'fastOutSlowIn': Curves.fastOutSlowIn,
  'easeOutBack': Curves.easeOutBack,
};

/// The JSON name of [curve]. Throws [UnsupportedError] for a curve that
/// is not in [namedCurves]. Internal.
String curveToJson(Curve curve) {
  for (final entry in namedCurves.entries) {
    if (identical(entry.value, curve)) return entry.key;
  }
  throw UnsupportedError(
    'curve $curve cannot be encoded; JSON supports '
    '${namedCurves.keys.join(', ')}',
  );
}
