import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

/// Monospace text style used for code samples.
TextStyle? codeTextStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Consolas', 'Courier'],
    );

/// A selectable code sample with a copy button.
class CodeBlock extends StatelessWidget {
  /// Creates a code block.
  const CodeBlock(this.code, {super.key});

  /// The code shown and copied.
  final String code;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Code copied')));
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 56, 16),
            child: SelectableText(code, style: codeTextStyle(context)),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: TapformButton.icon(
              icon: const Icon(Icons.copy),
              semanticLabel: 'Copy code',
              tooltip: 'Copy code',
              size: TapformButtonSize.small,
              onPressed: () => _copy(context),
            ),
          ),
        ],
      ),
    );
  }
}
