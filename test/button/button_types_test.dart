import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/button/core/button_shape.dart';
import 'package:tapform_widget_components/src/button/painting/button_backgrounds.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);

Material materialOf(WidgetTester tester, [Finder? within]) => tester.widget(
      find
          .descendant(
            of: within ?? find.byType(TapformButton),
            matching: find.byType(Material),
          )
          .first,
    );

Finder get backdrop => find.byType(BackdropFilter);

Finder get outerShadows => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is OuterShadowPainter,
    );

void main() {
  group('named constructors', () {
    testWidgets('each renders the matching Material button', (tester) async {
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: Column(
              children: [
                TapformButton.primary(label: 'P', onPressed: () {}),
                TapformButton.tonal(label: 'T', onPressed: () {}),
                TapformButton.outlined(label: 'O', onPressed: () {}),
                TapformButton.text(label: 'X', onPressed: () {}),
                TapformButton.pill(label: 'Pi', onPressed: () {}),
                TapformButton.gradient(label: 'G', onPressed: () {}),
                TapformButton.glass(label: 'Gl', onPressed: () {}),
                TapformButton.loading(
                  isLoading: true,
                  label: 'L',
                  onPressed: () {},
                ),
                TapformButton.icon(
                  icon: const Icon(Icons.add),
                  semanticLabel: 'Add',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      // primary, tonal, pill, gradient, glass and loading are FilledButtons;
      // the icon button defaults to the text appearance.
      expect(find.byType(FilledButton), findsNWidgets(6));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsNWidgets(2));
      expect(backdrop, findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('tonal uses the secondary container colours', (tester) async {
      await tester.pumpWidget(
        app(TapformButton.tonal(label: 'T', onPressed: () {})),
      );
      final scheme = ThemeData().colorScheme;
      final material = materialOf(tester);
      expect(material.color, scheme.secondaryContainer);
      expect(material.textStyle!.color, scheme.onSecondaryContainer);
    });

    testWidgets('backgroundOpacity softens the default fill', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.tonal(
            label: 'T',
            style: const TapformButtonStyle(backgroundOpacity: 0.5),
            onPressed: () {},
          ),
        ),
      );
      final scheme = ThemeData().colorScheme;
      expect(materialOf(tester).color!.a,
          closeTo(scheme.secondaryContainer.a * 0.5, 0.01));
    });

    testWidgets('icon buttons support every appearance', (tester) async {
      await tester.pumpWidget(
        app(
          Wrap(
            children: [
              for (final variant in TapformButtonVariant.values)
                TapformButton.icon(
                  icon: const Icon(Icons.favorite),
                  semanticLabel: variant.name,
                  variant: variant,
                  onPressed: () {},
                ),
            ],
          ),
        ),
      );
      // primary, gradient and glass are FilledButtons (tonal is a
      // FilledButton too, through FilledButton.tonal).
      expect(find.byType(FilledButton), findsNWidgets(4));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
      expect(backdrop, findsOneWidget);
      for (final variant in TapformButtonVariant.values) {
        expect(find.bySemanticsLabel(variant.name), findsOneWidget);
      }
    });

    testWidgets('icon buttons use the IconButton colours and circle',
        (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.icon(
            icon: const Icon(Icons.add),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
        ),
      );
      final scheme = ThemeData().colorScheme;
      final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.add)));
      expect(iconTheme.color, scheme.onSurfaceVariant);
      expect(iconTheme.size, 24);
      expect(materialOf(tester).shape, isA<CircleBorder>());
    });

    testWidgets('icon buttons honour the app IconButtonTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            iconButtonTheme: IconButtonThemeData(
              style: IconButton.styleFrom(
                foregroundColor: Colors.teal,
                shape: const RoundedRectangleBorder(),
              ),
            ),
          ),
          home: Scaffold(
            body: TapformButton.icon(
              icon: const Icon(Icons.add),
              semanticLabel: 'Add',
              onPressed: () {},
            ),
          ),
        ),
      );
      final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.add)));
      expect(iconTheme.color, Colors.teal);
      expect(materialOf(tester).shape, const RoundedRectangleBorder());
    });

    testWidgets('icon buttons support long press and a tooltip',
        (tester) async {
      var longPresses = 0;
      await tester.pumpWidget(
        app(
          TapformButton.icon(
            icon: const Icon(Icons.add),
            semanticLabel: 'Add',
            tooltip: 'Add one',
            onPressed: () {},
            onLongPress: () => longPresses++,
          ),
        ),
      );
      expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, 'Add one');
      await tester.longPress(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(longPresses, 1);
    });

    testWidgets('icon button sizes follow the size and keep a 48dp target',
        (tester) async {
      for (final (size, box) in [
        (TapformButtonSize.extraSmall, 32.0),
        (TapformButtonSize.medium, 48.0),
        (TapformButtonSize.extraLarge, 64.0),
      ]) {
        await tester.pumpWidget(
          app(
            TapformButton.icon(
              icon: const Icon(Icons.add),
              semanticLabel: 'Add',
              variant: TapformButtonVariant.primary,
              size: size,
              onPressed: () {},
            ),
          ),
        );
        final visual = tester.getSize(
          find
              .descendant(
                of: find.byType(FilledButton),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(visual, Size(box, box), reason: '$size');
        final target = tester.getSize(find.byType(FilledButton));
        expect(target.width, greaterThanOrEqualTo(48));
        expect(target.height, greaterThanOrEqualTo(48));
      }
    });
  });

  group('icon position', () {
    const leadingKey = Key('leading');
    const trailingKey = Key('trailing');
    Widget button({
      TapformIconPosition? position = TapformIconPosition.edges,
      bool leading = true,
      bool trailing = true,
      bool isFullWidth = true,
      TextAlign? textAlign,
      String label = 'Continue',
    }) =>
        TapformButton.primary(
          label: label,
          leadingIcon:
              leading ? const Icon(Icons.arrow_back, key: leadingKey) : null,
          trailingIcon: trailing
              ? const Icon(Icons.arrow_forward, key: trailingKey)
              : null,
          isFullWidth: isFullWidth,
          style: TapformButtonStyle(
            iconPosition: position,
            textAlign: textAlign,
          ),
          onPressed: () {},
        );

    Rect visual(WidgetTester tester) => tester.getRect(
          find
              .descendant(
                of: find.byType(TapformButton),
                matching: find.byType(Material),
              )
              .first,
        );

    testWidgets('edges pins the icons to the sides and centres the label',
        (tester) async {
      await tester.pumpWidget(app(button()));
      final box = visual(tester);
      // Medium size: 24dp horizontal padding.
      expect(tester.getRect(find.byKey(leadingKey)).left, box.left + 24);
      expect(tester.getRect(find.byKey(trailingKey)).right, box.right - 24);
      expect(tester.getCenter(find.text('Continue')).dx, box.center.dx);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('a single icon keeps the label centred', (tester) async {
      await tester.pumpWidget(app(button(trailing: false)));
      final box = visual(tester);
      expect(tester.getRect(find.byKey(leadingKey)).left, box.left + 24);
      expect(tester.getCenter(find.text('Continue')).dx, box.center.dx);
    });

    testWidgets('textAlign start puts the label after the leading icon',
        (tester) async {
      await tester.pumpWidget(app(button(textAlign: TextAlign.start)));
      final icon = tester.getRect(find.byKey(leadingKey));
      // The side is as wide as the wider icon, plus the 8dp spacing.
      expect(tester.getRect(find.text('Continue')).left, icon.right + 8);
    });

    testWidgets('edges mirrors in right-to-left text', (tester) async {
      await tester.pumpWidget(
        app(Directionality(textDirection: TextDirection.rtl, child: button())),
      );
      final box = visual(tester);
      expect(tester.getRect(find.byKey(leadingKey)).right, box.right - 24);
      expect(tester.getRect(find.byKey(trailingKey)).left, box.left + 24);
    });

    testWidgets('a long label wraps between the icons', (tester) async {
      tester.view.physicalSize = const Size(300, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(button(label: 'A rather long label that has to wrap')),
      );
      expect(tester.takeException(), isNull);
      final text = tester.getRect(find.textContaining('A rather'));
      expect(
          text.left, greaterThan(tester.getRect(find.byKey(leadingKey)).right));
      expect(
          text.right, lessThan(tester.getRect(find.byKey(trailingKey)).left));
    });

    testWidgets('without a forced width edges looks like besideLabel',
        (tester) async {
      await tester.pumpWidget(
        app(Center(child: button(isFullWidth: false))),
      );
      final edges = visual(tester);
      await tester.pumpWidget(
        app(Center(child: button(isFullWidth: false, position: null))),
      );
      expect(visual(tester), edges);
    });

    testWidgets('a fixed width also pins the icons', (tester) async {
      await tester.pumpWidget(
        app(
          Center(
            child: TapformButton.primary(
              label: 'Go',
              leadingIcon: const Icon(Icons.arrow_back, key: leadingKey),
              style: const TapformButtonStyle(
                width: 300,
                iconPosition: TapformIconPosition.edges,
              ),
              onPressed: () {},
            ),
          ),
        ),
      );
      final box = visual(tester);
      expect(box.width, 300);
      expect(tester.getRect(find.byKey(leadingKey)).left, box.left + 24);
    });

    testWidgets('edges works inside IntrinsicWidth', (tester) async {
      await tester.pumpWidget(
        app(
          Center(
            child: IntrinsicWidth(
              child: button(),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('the theme can set the icon position', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              TapformComponentsTheme(
                button: TapformButtonThemeData(
                  style: TapformButtonStyle(
                    iconPosition: TapformIconPosition.edges,
                  ),
                ),
              ),
            ],
          ),
          home: Scaffold(body: button(position: null)),
        ),
      );
      final box = visual(tester);
      expect(tester.getRect(find.byKey(leadingKey)).left, box.left + 24);
    });
  });

  group('shapes', () {
    Future<ShapeBorder> shapeOf(
      WidgetTester tester,
      TapformButtonStyle style,
    ) async {
      await tester.pumpWidget(
        app(TapformButton(label: 'Go', style: style, onPressed: () {})),
      );
      return materialOf(tester).shape!;
    }

    testWidgets('each shape maps to a ShapeBorder', (tester) async {
      expect(
        await shapeOf(
          tester,
          const TapformButtonStyle(shape: TapformButtonShape.square),
        ),
        const RoundedRectangleBorder(),
      );
      expect(
        await shapeOf(
          tester,
          const TapformButtonStyle(shape: TapformButtonShape.rounded),
        ),
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
      expect(
        await shapeOf(
          tester,
          const TapformButtonStyle(
            shape: TapformButtonShape.squircle,
            borderRadius: 10,
          ),
        ),
        isA<SquircleBorder>(),
      );
      expect(
        await shapeOf(
          tester,
          const TapformButtonStyle(shape: TapformButtonShape.stadium),
        ),
        const StadiumBorder(),
      );
      expect(
        await shapeOf(
          tester,
          const TapformButtonStyle(shape: TapformButtonShape.circle),
        ),
        const CircleBorder(),
      );
      expect(
        await shapeOf(
          tester,
          const TapformButtonStyle(customShape: BeveledRectangleBorder()),
        ),
        const BeveledRectangleBorder(),
      );
    });

    test('the squircle radius is clamped to half the shortest side', () {
      const border = SquircleBorder(radius: 100, side: BorderSide(width: 2));
      final small = border.borderFor(const Rect.fromLTWH(0, 0, 160, 48));
      expect(small.borderRadius, BorderRadius.circular(23));
      final normal = const SquircleBorder(radius: 4)
          .borderFor(const Rect.fromLTWH(0, 0, 160, 48));
      expect(normal.borderRadius, BorderRadius.circular(4 * 2.3));
      // Material replaces the side with copyWith; the clamping must survive.
      expect(border.copyWith(side: BorderSide.none), isA<SquircleBorder>());
      expect(
        ShapeBorder.lerp(border, const SquircleBorder(radius: 0), 0.5),
        isA<SquircleBorder>(),
      );
    });

    testWidgets('a zero radius gives a primary button square corners',
        (tester) async {
      expect(
        await shapeOf(tester, const TapformButtonStyle(borderRadius: 0)),
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      );
    });

    testWidgets('pill forces a stadium over the theme shape', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.pill(
            label: 'Go',
            variant: TapformButtonVariant.outlined,
            onPressed: () {},
          ),
          components: const TapformComponentsTheme(
            button: TapformButtonThemeData(
              style: TapformButtonStyle(shape: TapformButtonShape.square),
            ),
          ),
        ),
      );
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(materialOf(tester).shape, isA<StadiumBorder>());
    });
  });

  group('gradient', () {
    Ink inkOf(WidgetTester tester) => tester.widget(find.byType(Ink));

    testWidgets('paints the gradient as ink under a transparent Material',
        (tester) async {
      const gradient = LinearGradient(colors: [red, blue]);
      await tester.pumpWidget(
        app(
          TapformButton.gradient(
            label: 'Go',
            gradient: gradient,
            onPressed: () {},
          ),
        ),
      );
      expect(materialOf(tester).color, Colors.transparent);
      final decoration = inkOf(tester).decoration! as ShapeDecoration;
      expect(decoration.gradient, gradient);
    });

    testWidgets('picks a readable foreground for light and dark gradients',
        (tester) async {
      Future<Color?> foregroundFor(List<Color> colors) async {
        await tester.pumpWidget(
          app(
            TapformButton.gradient(
              label: 'Go',
              gradient: LinearGradient(colors: colors),
              onPressed: () {},
            ),
          ),
        );
        return materialOf(tester).textStyle!.color;
      }

      expect(
        await foregroundFor(const [Color(0xFFFFF59D), Color(0xFFFFFFFF)]),
        const Color(0xFF111111),
      );
      expect(
        await foregroundFor(const [Color(0xFF0D47A1), Color(0xFF4A148C)]),
        const Color(0xFFFFFFFF),
      );
    });

    testWidgets('warns in debug when the foreground contrast is too low',
        (tester) async {
      final messages = <String>[];
      final previous = debugPrint;
      debugPrint = (message, {wrapWidth}) => messages.add(message ?? '');
      try {
        await tester.pumpWidget(
          app(
            TapformButton.gradient(
              label: 'Go',
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFEEEEEE)],
              ),
              style: const TapformButtonStyle(
                foregroundColor: Color(0xFFDDDDDD),
              ),
              onPressed: () {},
            ),
          ),
        );
        // Rebuilding does not repeat the warning.
        await tester.pump();
      } finally {
        debugPrint = previous;
      }
      expect(messages.single, contains('contrast'));
    });

    testWidgets('shows the disabled colour instead of the gradient',
        (tester) async {
      await tester.pumpWidget(
        app(
          const TapformButton.gradient(
            label: 'Go',
            gradient: LinearGradient(colors: [red, blue]),
            style: TapformButtonStyle(disabledBackgroundColor: red),
            onPressed: null,
          ),
        ),
      );
      final decoration = inkOf(tester).decoration! as ShapeDecoration;
      expect(decoration.gradient, isNull);
      expect(decoration.color, red);
    });

    testWidgets('animateGradient rotates the gradient until motion is reduced',
        (tester) async {
      Widget button({required bool reduce}) => app(
            TapformButton.gradient(
              label: 'Go',
              animateGradient: true,
              onPressed: () {},
            ),
            disableAnimations: reduce,
          );

      await tester.pumpWidget(button(reduce: false));
      final first = (inkOf(tester).decoration! as ShapeDecoration).gradient!;
      await tester.pump(const Duration(seconds: 1));
      final later = (inkOf(tester).decoration! as ShapeDecoration).gradient!;
      expect(later.transform, isNotNull);
      expect(later, isNot(first));
      expect(tester.binding.hasScheduledFrame, isTrue);

      await tester.pumpWidget(button(reduce: true));
      await tester.pumpAndSettle();
      expect(
        (inkOf(tester).decoration! as ShapeDecoration).gradient!.transform,
        isNull,
      );
    });

    testWidgets('custom shadows are painted outside the shape', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.gradient(
            label: 'Go',
            style: const TapformButtonStyle(
              shadows: [BoxShadow(color: red, blurRadius: 8)],
            ),
            onPressed: () {},
          ),
        ),
      );
      expect(outerShadows, findsOneWidget);
      // The Material must not clip the shadow away.
      expect(materialOf(tester).clipBehavior, Clip.none);
    });

    testWidgets('shadows also work on solid buttons', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.primary(
            label: 'Go',
            style: const TapformButtonStyle(
              shadows: [BoxShadow(color: red, blurRadius: 8)],
            ),
            onPressed: () {},
          ),
        ),
      );
      expect(outerShadows, findsOneWidget);
      expect(materialOf(tester).color, ThemeData().colorScheme.primary);
    });
  });

  group('glass', () {
    testWidgets('blurs the backdrop with the configured sigma', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.glass(
            label: 'Go',
            glass: const TapformGlassStyle(blurSigma: 20),
            onPressed: () {},
          ),
        ),
      );
      final filter = tester.widget<BackdropFilter>(backdrop).filter;
      expect(
        filter,
        ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      );
      expect(find.byType(ClipPath), findsWidgets);
      expect(
        materialOf(tester).textStyle!.color,
        ThemeData().colorScheme.onSurface,
      );
    });

    testWidgets('uses the opaque fallback when asked', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.glass(
            label: 'Go',
            glass: const TapformGlassStyle(
              useFallback: true,
              fallbackColor: red,
            ),
            onPressed: () {},
          ),
        ),
      );
      expect(backdrop, findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is ColoredBox && w.color == red),
        findsOneWidget,
      );
    });

    testWidgets('uses the fallback when the platform asks for high contrast',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(highContrast: true),
            child: Scaffold(
              body: TapformButton.glass(label: 'Go', onPressed: () {}),
            ),
          ),
        ),
      );
      expect(backdrop, findsNothing);
    });

    testWidgets('theme glass settings merge with the widget settings',
        (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton.glass(
            label: 'Go',
            glass: const TapformGlassStyle(blurSigma: 4),
            onPressed: () {},
          ),
          components: const TapformComponentsTheme(
            button: TapformButtonThemeData(
              variants: {
                TapformButtonVariant.glass: TapformButtonStyle(
                  glass: TapformGlassStyle(blurSigma: 30, useFallback: false),
                ),
              },
            ),
          ),
        ),
      );
      expect(
        tester.widget<BackdropFilter>(backdrop).filter,
        ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      );
    });
  });

  group('motion', () {
    AnimatedScale scaleOf(WidgetTester tester) =>
        tester.widget(find.byType(AnimatedScale));

    testWidgets('the button scales down while pressed', (tester) async {
      await tester.pumpWidget(
        app(TapformButton(label: 'Go', onPressed: () {})),
      );
      expect(scaleOf(tester).scale, 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(FilledButton)),
      );
      await tester.pump();
      expect(scaleOf(tester).scale, 0.96);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scaleOf(tester).scale, 1);
    });

    testWidgets('theme and widget motion settings apply', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            motion: const TapformButtonMotion(pressScale: 0.9),
            onPressed: () {},
          ),
          components: const TapformComponentsTheme(
            button: TapformButtonThemeData(
              motion: TapformButtonMotion(
                pressScale: 0.5,
                duration: Duration(milliseconds: 77),
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(FilledButton)),
      );
      await tester.pump();
      expect(scaleOf(tester).scale, 0.9);
      expect(scaleOf(tester).duration, const Duration(milliseconds: 77));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('no press animation with reduced motion or when disabled',
        (tester) async {
      for (final widget in [
        app(TapformButton(label: 'Go', onPressed: () {}),
            disableAnimations: true),
        app(
          TapformButton(
            label: 'Go',
            motion: TapformButtonMotion.none,
            onPressed: () {},
          ),
        ),
      ]) {
        await tester.pumpWidget(widget);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(FilledButton)),
        );
        await tester.pump();
        expect(scaleOf(tester).scale, 1);
        expect(scaleOf(tester).duration, Duration.zero);
        await gesture.up();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('haptic feedback plays only when enabled', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      bool lightImpact(MethodCall call) =>
          call.method == 'HapticFeedback.vibrate' &&
          call.arguments == 'HapticFeedbackType.lightImpact';

      await tester
          .pumpWidget(app(TapformButton(label: 'Go', onPressed: () {})));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(calls.where(lightImpact), isEmpty);

      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            motion: const TapformButtonMotion(enableHapticFeedback: true),
            onPressed: () {},
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(calls.where(lightImpact), hasLength(1));
    });
  });

  group('states', () {
    testWidgets('focus draws a 2px ring in the foreground colour',
        (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      tester.binding.focusManager.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await tester.pumpWidget(
        app(TapformButton(label: 'Go', focusNode: node, onPressed: () {})),
      );
      final shape = materialOf(tester).shape! as OutlinedBorder;
      expect(shape.side, BorderSide.none);
      node.requestFocus();
      await tester.pumpAndSettle();
      final focused = materialOf(tester).shape! as OutlinedBorder;
      expect(focused.side.width, 2);
      expect(focused.side.color, ThemeData().colorScheme.onPrimary);
    });

    testWidgets('onLongPress fires, but not while loading', (tester) async {
      var count = 0;
      Widget button({bool? loading}) => app(
            TapformButton(
              label: 'Go',
              isLoading: loading,
              onPressed: () {},
              onLongPress: () => count++,
            ),
          );
      await tester.pumpWidget(button());
      await tester.longPress(find.byType(FilledButton));
      expect(count, 1);
      await tester.pumpWidget(button(loading: true));
      await tester.longPress(find.byType(FilledButton));
      expect(count, 1);
    });

    testWidgets('a long-press-only button is enabled', (tester) async {
      await tester.pumpWidget(
        app(TapformButton(label: 'Go', onPressed: null, onLongPress: () {})),
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isTrue,
      );
    });

    testWidgets('a custom mouse cursor applies when enabled', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            mouseCursor: SystemMouseCursors.help,
            onPressed: () {},
          ),
        ),
      );
      final style =
          tester.widget<FilledButton>(find.byType(FilledButton)).style!;
      expect(
        style.mouseCursor!.resolve(<WidgetState>{}),
        SystemMouseCursors.help,
      );
      expect(
        style.mouseCursor!.resolve({WidgetState.disabled}),
        SystemMouseCursors.basic,
      );
    });
  });

  group('loading', () {
    testWidgets('keeps its size, shows loadingText and announces it',
        (tester) async {
      final semantics = tester.ensureSemantics();
      Widget button(bool loading) => app(
            TapformButton.loading(
              isLoading: loading,
              label: 'Pay',
              loadingText: 'Processing payment',
              onPressed: () {},
            ),
          );
      await tester.pumpWidget(button(false));
      final idle = tester.getSize(find.byType(FilledButton));
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.pumpWidget(button(true));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getSize(find.byType(FilledButton)), idle);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        matchesSemantics(
          label: 'Pay',
          value: 'Processing payment',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('a custom loading widget and indicator style', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformButton.loading(
            isLoading: true,
            label: 'Go',
            loadingWidget: Text('…', key: Key('custom')),
            onPressed: null,
          ),
        ),
      );
      expect(find.byKey(const Key('custom')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.pumpWidget(
        app(
          TapformButton.loading(
            isLoading: true,
            label: 'Go',
            style: const TapformButtonStyle(
              loadingIndicatorSize: 30,
              loadingIndicatorColor: red,
            ),
            onPressed: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final indicator = find.byType(CircularProgressIndicator);
      expect(tester.getSize(indicator), const Size(30, 30));
      expect(
        tester.widget<CircularProgressIndicator>(indicator).color,
        red,
      );
    });

    testWidgets('an async action restores interaction when it completes',
        (tester) async {
      final completer = Completer<void>();
      var presses = 0;
      await tester.pumpWidget(
        app(
          TapformButton.glass(
            label: 'Go',
            onPressed: () {
              presses++;
              return completer.future;
            },
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      expect(presses, 1);
      completer.complete();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      expect(presses, 2);
    });
  });

  group('layout', () {
    testWidgets('sizes and the 48dp target hold on desktop', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        await tester.pumpWidget(
          app(
            TapformButton(
              label: 'Go',
              size: TapformButtonSize.extraSmall,
              onPressed: () {},
            ),
          ),
        );
        expect(materialSizeOf(tester).height, 32);
        expect(tester.getSize(find.byType(FilledButton)).height, 48);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('shrinkWrap opts out of the padded tap target', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            size: TapformButtonSize.extraSmall,
            style: const TapformButtonStyle(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)).height, 32);
    });

    testWidgets('fixed and maximum sizes apply', (tester) async {
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'Go',
            style: const TapformButtonStyle(width: 200, height: 60),
            onPressed: () {},
          ),
        ),
      );
      expect(materialSizeOf(tester), const Size(200, 60));
      await tester.pumpWidget(
        app(
          TapformButton(
            label: 'A rather long label that wants to be wide',
            style: const TapformButtonStyle(maxWidth: 150),
            onPressed: () {},
          ),
        ),
      );
      expect(materialSizeOf(tester).width, 150);
      expect(tester.takeException(), isNull);
    });

    testWidgets('icons follow right-to-left text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: TapformButton(
                  label: 'Next',
                  leadingIcon: const Icon(Icons.arrow_back, key: Key('lead')),
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final lead = tester.getCenter(find.byKey(const Key('lead'))).dx;
      final label = tester.getCenter(find.text('Next')).dx;
      expect(lead, greaterThan(label));
    });
  });
}

Size materialSizeOf(WidgetTester tester) => tester.getSize(materialFinder);

Finder get materialFinder => find
    .descendant(
      of: find.byType(FilledButton),
      matching: find.byType(Material),
    )
    .first;
