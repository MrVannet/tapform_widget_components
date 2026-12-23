import 'package:flutter/material.dart';

/// A titled group of demo widgets.
class Section extends StatelessWidget {
  /// Creates a section.
  const Section({super.key, required this.title, required this.children});

  /// Heading of the section.
  final String title;

  /// Content of the section.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
