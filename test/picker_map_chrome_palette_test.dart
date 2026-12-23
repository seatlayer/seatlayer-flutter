// Chrome drawn on the map follows the MAP's palette, not the picker's side.
//
// The immersive scene is dark whatever side the picker is on. Anything capping
// that surface has to go dark with it, or it reads as a mistake: the first
// 3D screenshots show a white cart sheet over a dark venue, beside a header
// and legend that had already gone dark.
//
// The test-mode badge is the one piece that keeps ONE recipe on every ground —
// a tint of the warning colour over the surface behind it — because an
// environment flag that changes its clothes reads as a different state of the
// event rather than the same fact.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_cart_sheet.dart';
import 'package:seatlayer/src/picker/picker_map_controls.dart';
import 'package:seatlayer/src/picker/picker_status_views.dart';
import 'package:seatlayer/src/picker/picker_tokens.g.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_theme.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// The picker in the immersive scene.
Map<String, Object?> _inVenue3D({int revision = 3}) {
  final snapshot = pickerSnapshot(revision: revision);
  (snapshot['map']! as Map<String, Object?>)['buyerView'] = 'venue3d';
  return snapshot;
}

Color _badgeGround(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .ancestor(
          of: find.text('Test mode'),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as BoxDecoration).color!;
}

Color _badgeInk(WidgetTester tester) =>
    tester.widget<Text>(find.text('Test mode')).style!.color!;

Color _sheetGround(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byType(SeatLayerCartSheet),
            matching: find.byType(Material),
          )
          .first,
    )
    .color!;

void main() {
  /// The badge's recipe, resolved against [surface].
  ///
  /// Deliberately the production resolvers rather than a copy of their
  /// arithmetic: a duplicated blend constant is what let the ink drift away
  /// from its ground unnoticed. The ink is whatever clears the floor while
  /// keeping the most amber, so the test asserts the floor, not a colour.
  ({Color ground, Color ink}) badgeRecipe(
          Color warning, Color surface, Color text) =>
      (
        ground: Color.alphaBlend(
          warning.withAlpha(
            (SeatLayerOpacityTokens.warnPillWash * 255).round(),
          ),
          surface,
        ),
        ink: seatLayerWarnPillInk(warning, text, surface),
      );

  /// WCAG relative contrast, so the badge's promise can be asserted directly.
  double contrast(Color a, Color b) {
    final first = a.computeLuminance() + 0.05;
    final second = b.computeLuminance() + 0.05;
    return first > second ? first / second : second / first;
  }

  /// The badge is a safety notice, so its ink must be readable on its own
  /// ground — the warning WASH over the surface, never the bare surface.
  void expectBadgeReadable(WidgetTester tester) {
    expect(
      contrast(_badgeInk(tester), _badgeGround(tester)),
      greaterThanOrEqualTo(4.5),
      reason: 'the test-mode badge must clear 4.5:1 on its own wash',
    );
  }

  testWidgets('the test badge is a warning tint of the light map',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const SeatLayerPickerTestModeIndicator(compact: true),
        themeMode: SeatLayerThemeMode.light,
      ),
    );
    map.emit(pickerSnapshot());
    await tester.pumpAndSettle();

    final want = badgeRecipe(
      SeatLayerLightTokens.warning,
      SeatLayerLightTokens.surface,
      SeatLayerLightTokens.text,
    );
    expect(_badgeGround(tester), want.ground);
    expect(_badgeInk(tester), want.ink);
    expectBadgeReadable(tester);
    // Never the solid amber lozenge: on a map it reads as a highlighter
    // stripe left on the screen.
    expect(_badgeGround(tester), isNot(SeatLayerLightTokens.warning));
  });

  testWidgets('the same recipe carries onto a dark map', (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const SeatLayerPickerTestModeIndicator(compact: true),
        themeMode: SeatLayerThemeMode.dark,
      ),
    );
    map.emit(pickerSnapshot());
    await tester.pumpAndSettle();

    final want = badgeRecipe(
      SeatLayerDarkTokens.warning,
      SeatLayerDarkTokens.surface,
      SeatLayerDarkTokens.text,
    );
    expect(_badgeGround(tester), want.ground);
    expect(_badgeInk(tester), want.ink);
    expectBadgeReadable(tester);
  });

  testWidgets('the badge goes dark inside the scene, on a LIGHT picker',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        const SeatLayerPickerTestModeIndicator(compact: true),
        themeMode: SeatLayerThemeMode.light,
      ),
    );
    map.emit(_inVenue3D());
    await tester.pumpAndSettle();

    final want = badgeRecipe(
      SeatLayerDarkTokens.warning,
      SeatLayerDarkTokens.surface,
      SeatLayerDarkTokens.text,
    );
    expect(_badgeGround(tester), want.ground);
    expect(_badgeInk(tester), want.ink);
    expectBadgeReadable(tester);
  });

  testWidgets('the cart sheet takes the scene palette, like the header',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);

    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerCartSheet(
          expanded: false,
          onExpandedChanged: (_) {},
          onCheckout: (_) {},
        ),
        themeMode: SeatLayerThemeMode.light,
      ),
    );
    map.emit(pickerSnapshot());
    await tester.pumpAndSettle();
    expect(_sheetGround(tester), SeatLayerLightTokens.background);

    map.emit(_inVenue3D(revision: 4));
    await tester.pumpAndSettle();
    expect(_sheetGround(tester), SeatLayerDarkTokens.background);
  });

  test('a floating control is a light plate on light and a raised one on dark',
      () {
    double contrast(Color a, Color b) {
      final first = a.computeLuminance() + 0.05;
      final second = b.computeLuminance() + 0.05;
      return first > second ? first / second : second / first;
    }

    for (final (ground, line, ink, map) in <(Color, Color, Color, Color)>[
      (
        SeatLayerLightTokens.chrome,
        SeatLayerLightTokens.chromeLine,
        SeatLayerLightTokens.text,
        SeatLayerLightTokens.mapBackground,
      ),
      (
        SeatLayerDarkTokens.chrome,
        SeatLayerDarkTokens.chromeLine,
        SeatLayerDarkTokens.text,
        SeatLayerDarkTokens.mapBackground,
      ),
    ]) {
      // The glyph says what the control is, so the glyph has to read.
      expect(contrast(ink, ground), greaterThanOrEqualTo(7));
      // Lighter than the map in both themes: it is lifted off it.
      expect(
        ground.computeLuminance(),
        greaterThan(map.computeLuminance()),
      );
      // The edge is quiet. The shadow and the glyph do its work.
      expect(contrast(Color.alphaBlend(line, ground), ground), lessThan(1.6));
    }
  });

  testWidgets('more contrast puts the edge of a map button in the ink',
      (tester) async {
    for (final strong in <bool>[false, true]) {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      usePhoneSurface(tester);
      await tester.pumpWidget(
        pickerHarness(
          map,
          MediaQuery(
            data: MediaQueryData(highContrast: strong),
            child: const SeatLayerPickerShowWholeVenueButton(),
          ),
          themeMode: SeatLayerThemeMode.light,
        ),
      );
      map.emit(pickerSnapshot());
      await tester.pumpAndSettle();
      final plate = tester
          .widget<AnimatedContainer>(
            find.descendant(
              of: find.byType(SeatLayerPickerShowWholeVenueButton),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .decoration! as ShapeDecoration;
      expect(
        (plate.shape as StadiumBorder).side.color,
        strong ? SeatLayerLightTokens.text : SeatLayerLightTokens.chromeLine,
      );
      expect(plate.color, SeatLayerLightTokens.chrome);
      expect(plate.shadows, isNotEmpty);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a map button with nothing to do dims and lies flat',
      (tester) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(map, const SeatLayerPickerZoomInButton()),
    );
    map.emit(pickerSnapshot(canZoomIn: false));
    await tester.pumpAndSettle();
    final button = find.byType(SeatLayerPickerZoomInButton);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.descendant(of: button, matching: find.byType(AnimatedOpacity)),
          )
          .opacity,
      SeatLayerOpacityTokens.mapControlDisabled,
    );
    final plate = tester
        .widget<AnimatedContainer>(
          find.descendant(of: button, matching: find.byType(AnimatedContainer)),
        )
        .decoration! as ShapeDecoration;
    expect(plate.shadows, isEmpty);
  });
}
