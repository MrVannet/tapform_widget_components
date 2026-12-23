import 'package:flutter/material.dart';

import 'tapform_button_style.dart';
import 'tapform_button_types.dart';

/// Package default geometry for each button size. Internal.
///
/// Only geometry and typography are set here; colours always come from the
/// theme layers or the Material `ColorScheme`. Heights are minimums, so
/// large text can make a button taller instead of clipping it.
TapformButtonStyle buttonSizeTokens(
  TapformButtonSize size,
  TextTheme textTheme, {
  required bool iconOnly,
}) {
  if (iconOnly) {
    final (double box, double icon) = switch (size) {
      TapformButtonSize.extraSmall => (32, 16),
      TapformButtonSize.small => (40, 20),
      TapformButtonSize.medium => (48, 24),
      TapformButtonSize.large => (56, 28),
      TapformButtonSize.extraLarge => (64, 32),
    };
    return TapformButtonStyle(
      minHeight: box,
      minWidth: box,
      iconSize: icon,
      padding: EdgeInsets.zero,
    );
  }
  return switch (size) {
    TapformButtonSize.extraSmall => TapformButtonStyle(
        minHeight: 32,
        minWidth: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        iconSize: 16,
        iconSpacing: 6,
        textStyle: textTheme.labelMedium,
      ),
    TapformButtonSize.small => TapformButtonStyle(
        minHeight: 40,
        minWidth: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        iconSize: 18,
        iconSpacing: 8,
        textStyle: textTheme.labelLarge,
      ),
    TapformButtonSize.medium => TapformButtonStyle(
        minHeight: 48,
        minWidth: 64,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        iconSize: 20,
        iconSpacing: 8,
        textStyle: textTheme.labelLarge,
      ),
    TapformButtonSize.large => TapformButtonStyle(
        minHeight: 56,
        minWidth: 72,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        iconSize: 24,
        iconSpacing: 10,
        textStyle: textTheme.titleMedium,
      ),
    TapformButtonSize.extraLarge => TapformButtonStyle(
        minHeight: 64,
        minWidth: 80,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        iconSize: 28,
        iconSpacing: 12,
        textStyle: textTheme.titleLarge,
      ),
  };
}
