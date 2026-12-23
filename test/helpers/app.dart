import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

/// Wraps [child] in a MaterialApp with an optional components theme.
Widget app(
  Widget child, {
  TapformComponentsTheme? components,
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    theme: ThemeData(
      brightness: brightness,
      extensions: [if (components != null) components],
    ),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}
