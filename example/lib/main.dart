import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import 'pages/buttons_page.dart';
import 'pages/form_page.dart';
import 'pages/json_page.dart';
import 'pages/marquee_text.dart';
import 'pages/styles_page.dart';
import 'pages/text_fields_page.dart';

void main() => runApp(const GalleryApp());

/// Name shown in the app bar and, on the web, the browser tab.
const appTitle = 'Tapform Widget Components';

/// Live style settings edited from the gallery.
class StyleSettings {
  /// Creates style settings.
  const StyleSettings({
    this.themeMode = ThemeMode.system,
    this.seedColor = Colors.indigo,
    this.radius = 12,
    this.jsonTheme,
  });

  /// Light, dark or system brightness.
  final ThemeMode themeMode;

  /// Seed of the Material colour scheme.
  final Color seedColor;

  /// Corner radius for buttons and text fields.
  final double radius;

  /// A theme loaded from JSON; replaces the control-based theme when set.
  final TapformComponentsTheme? jsonTheme;

  /// Returns a copy with the given values replaced.
  StyleSettings copyWith({
    ThemeMode? themeMode,
    Color? seedColor,
    double? radius,
    TapformComponentsTheme? jsonTheme,
    bool clearJsonTheme = false,
  }) {
    return StyleSettings(
      themeMode: themeMode ?? this.themeMode,
      seedColor: seedColor ?? this.seedColor,
      radius: radius ?? this.radius,
      jsonTheme: clearJsonTheme ? null : jsonTheme ?? this.jsonTheme,
    );
  }
}

/// The gallery application.
class GalleryApp extends StatefulWidget {
  /// Creates the gallery application.
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  StyleSettings _settings = const StyleSettings();

  void _update(StyleSettings settings) => setState(() => _settings = settings);

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _settings.seedColor,
      brightness: brightness,
    );
    final components = _settings.jsonTheme ??
        TapformComponentsTheme(
          button: TapformButtonThemeData(
            style: TapformButtonStyle(borderRadius: _settings.radius),
            customVariants: {
              'danger': TapformButtonStyle(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
            },
          ),
          textField: TapformTextFieldThemeData(
            style: TapformTextFieldStyle(
              borderRadius: BorderRadius.circular(_settings.radius),
            ),
          ),
        );
    return ThemeData(colorScheme: scheme, extensions: [components]);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      themeMode: _settings.themeMode,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: GalleryHome(settings: _settings, onChanged: _update),
    );
  }
}

/// The gallery's home screen with one tab per demo.
class GalleryHome extends StatefulWidget {
  /// Creates the home screen.
  const GalleryHome({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  /// Current style settings.
  final StyleSettings settings;

  /// Called with new style settings.
  final ValueChanged<StyleSettings> onChanged;

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

class _GalleryHomeState extends State<GalleryHome> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final pages = [
      ButtonsPage(settings: settings, onChanged: widget.onChanged),
      StylesPage(settings: settings),
      const TextFieldsPage(),
      const FormPage(),
      JsonPage(settings: settings, onChanged: widget.onChanged),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const MarqueeText(appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  tooltip: 'Light',
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  tooltip: 'System',
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  tooltip: 'Dark',
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) => widget.onChanged(
                settings.copyWith(themeMode: selection.single),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.smart_button), label: 'Buttons'),
          NavigationDestination(icon: Icon(Icons.palette), label: 'Styles'),
          NavigationDestination(icon: Icon(Icons.text_fields), label: 'Fields'),
          NavigationDestination(icon: Icon(Icons.fact_check), label: 'Form'),
          NavigationDestination(icon: Icon(Icons.data_object), label: 'JSON'),
        ],
      ),
    );
  }
}
