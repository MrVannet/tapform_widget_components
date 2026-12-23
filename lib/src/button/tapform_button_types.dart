/// The visual appearance of a `TapformButton`.
///
/// The appearance is independent of the button's shape
/// (`TapformButtonShape`) and size (`TapformButtonSize`): any appearance
/// can be combined with any shape, and icon-only buttons support every
/// appearance.
enum TapformButtonVariant {
  /// A solid, high-emphasis button filled with the primary colour
  /// (Material `FilledButton`).
  primary,

  /// A soft, medium-emphasis button filled with the secondary container
  /// colour and without a border (Material `FilledButton.tonal`).
  tonal,

  /// A transparent button with a border (Material `OutlinedButton`).
  outlined,

  /// A transparent, low-emphasis button without a border (Material
  /// `TextButton`). For icon-only buttons this is the plain, transparent
  /// `IconButton` look.
  text,

  /// A button filled with a `Gradient`, drawn so that the press, hover and
  /// focus highlights stay visible.
  gradient,

  /// A translucent, blurred "glass" button inspired by iOS materials. See
  /// `TapformGlassStyle`.
  glass,
}

/// The size of a `TapformButton`.
///
/// Sizes set the minimum visual height, padding, icon size and label text
/// style; text scaling can make a button taller. Whatever the visual size,
/// the interactive area is at least 48×48 logical pixels unless
/// `TapformButtonStyle.tapTargetSize` is set to
/// `MaterialTapTargetSize.shrinkWrap`.
enum TapformButtonSize {
  /// 32 logical pixels high.
  extraSmall,

  /// 40 logical pixels high.
  small,

  /// 48 logical pixels high.
  medium,

  /// 56 logical pixels high.
  large,

  /// 64 logical pixels high.
  extraLarge,
}

/// The geometry of a `TapformButton`, independent of its appearance.
///
/// For any other geometry, set `TapformButtonStyle.customShape`.
enum TapformButtonShape {
  /// Sharp corners.
  square,

  /// Circular corners with `TapformButtonStyle.borderRadius` (default
  /// 12 logical pixels). Used when only a border radius is set.
  rounded,

  /// Continuous ("squircle") corners, the smooth curvature used by iOS.
  /// `TapformButtonStyle.borderRadius` sets the visual corner size (default
  /// 12 logical pixels).
  squircle,

  /// Fully rounded ends (a pill). The Material 3 default, used when neither
  /// a shape nor `TapformButtonStyle.borderRadius` is set.
  stadium,

  /// A circle. The default for icon-only buttons; best with equal width and
  /// height.
  circle,
}

/// Where a `TapformButton` places its leading and trailing icons.
enum TapformIconPosition {
  /// Icons sit next to the label, and the three are centred together.
  besideLabel,

  /// Icons are pinned to the start and end edges and the label stays centred
  /// between them, even with a single icon.
  ///
  /// Takes effect when the button is wider than its content, which is the
  /// case with `TapformButton.isFullWidth` or a fixed
  /// `TapformButtonStyle.width`. Otherwise the button looks the same as with
  /// [besideLabel].
  ///
  /// The label's position between the icons follows
  /// `TapformButtonStyle.textAlign` (centred by default).
  edges,
}
