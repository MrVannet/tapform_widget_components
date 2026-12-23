import 'package:flutter/services.dart';

// Helpers shared by the package's input formatters. Internal.

/// The caret offset in [value], or the end of the text when the selection
/// is invalid.
int caretOf(TextEditingValue value) {
  final selection = value.selection;
  if (!selection.isValid) return value.text.length;
  return selection.extentOffset.clamp(0, value.text.length);
}

/// When the edit from [oldValue] to [newValue] deleted a single character
/// for which [isLiteral] is true (a separator the formatter re-inserts),
/// also deletes the significant character next to it, in the direction of
/// the deletion. Otherwise returns [newValue].
///
/// Without this, backspacing over an inserted separator would do nothing,
/// because the formatter puts it straight back.
TextEditingValue expandLiteralDeletion(
  TextEditingValue oldValue,
  TextEditingValue newValue,
  bool Function(String char) isLiteral,
) {
  final old = oldValue.text;
  final text = newValue.text;
  if (old.length - text.length != 1) return newValue;
  if (!oldValue.selection.isValid || !oldValue.selection.isCollapsed) {
    return newValue;
  }
  if (!newValue.selection.isValid || !newValue.selection.isCollapsed) {
    return newValue;
  }
  final oldCaret = oldValue.selection.baseOffset;
  final newCaret = newValue.selection.baseOffset;

  // Backspace: the character before the old caret was removed.
  if (newCaret == oldCaret - 1 && oldCaret >= 1) {
    final removed = oldCaret - 1;
    if (old.substring(0, removed) + old.substring(oldCaret) != text) {
      return newValue;
    }
    if (!isLiteral(old[removed])) return newValue;
    var target = removed - 1;
    while (target >= 0 && isLiteral(old[target])) {
      target--;
    }
    if (target < 0) return newValue;
    final expanded = old.substring(0, target) + old.substring(oldCaret);
    return TextEditingValue(
      text: expanded,
      selection: TextSelection.collapsed(offset: target),
    );
  }

  // Forward delete: the character after the caret was removed.
  if (newCaret == oldCaret && oldCaret < old.length) {
    if (old.substring(0, oldCaret) + old.substring(oldCaret + 1) != text) {
      return newValue;
    }
    if (!isLiteral(old[oldCaret])) return newValue;
    var target = oldCaret + 1;
    while (target < old.length && isLiteral(old[target])) {
      target++;
    }
    if (target >= old.length) return newValue;
    final expanded = old.substring(0, oldCaret) + old.substring(target + 1);
    return TextEditingValue(
      text: expanded,
      selection: TextSelection.collapsed(offset: oldCaret),
    );
  }
  return newValue;
}

/// The offset in [text] just after its [count]th significant character,
/// as decided by [isSignificant]. With a [count] of zero, the offset of the
/// first significant character (or 0).
int offsetAfterSignificant(
  String text,
  int count,
  bool Function(String char) isSignificant,
) {
  if (count <= 0) return 0;
  var seen = 0;
  for (var i = 0; i < text.length; i++) {
    if (isSignificant(text[i])) {
      seen++;
      if (seen == count) return i + 1;
    }
  }
  return text.length;
}

/// Returns [newValue] when the formatter left [text] and [caret] unchanged
/// (keeping the IME composing region), otherwise a new value with a
/// collapsed caret and no composing region.
TextEditingValue resultValue(
  TextEditingValue newValue,
  String text,
  int caret,
) {
  if (text == newValue.text &&
      newValue.selection.isValid &&
      newValue.selection.isCollapsed &&
      newValue.selection.baseOffset == caret) {
    return newValue;
  }
  return TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: caret.clamp(0, text.length)),
  );
}
