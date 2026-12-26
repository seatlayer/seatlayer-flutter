// A host's brand colour can be close to the ground it marks something on: a
// yellow on white, a navy on the dark plate. What the accent says there has to
// be seen all the same. So does the word on the button that removes a seat.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/payloads.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_map_disc.dart';
import 'package:seatlayer/src/picker/picker_ticket_tiers.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_theme.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

double _contrast(Color one, Color other) {
  final a = one.computeLuminance();
  final b = other.computeLuminance();
  return (math.max(a, b) + .05) / (math.min(a, b) + .05);
}

const Color _yellow = Color(0xFFFFD400);
const Color _navy = Color(0xFF14213D);
const Color _violetLight = Color(0xFF5B4B8A);
const Color _violetDark = Color(0xFF9B8AFB);

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  required Brightness brightness,
  Color? accent,
}) async {
  final map = FakePickerMap();
  addTearDown(map.dispose);
  usePhoneSurface(tester);
  await tester.pumpWidget(
    pickerHarness(
      map,
      KeyedSubtree(key: UniqueKey(), child: Center(child: child)),
      theme: accent == null ? null : SeatLayerPickerThemeData(accent: accent),
      platformBrightness: brightness,
    ),
  );
  map.emit(pickerSnapshot());
  await pumpToRest(tester);
}

void main() {
  for (final brightness in Brightness.values) {
    // The picker's own accent, which stays as it is.
    final own = brightness == Brightness.light ? _violetLight : _violetDark;

    testWidgets('the chosen ticket type is marked, ${brightness.name}',
        (tester) async {
      for (final accent in <Color>[own, _yellow, _navy]) {
        await _show(
          tester,
          SeatLayerPickerSeatTierChoice(
            tier: const CategoryTier(id: 'adult', name: 'Adult', price: 25),
            currency: 'EUR',
            selected: true,
            enabled: true,
            onTap: () {},
          ),
          brightness: brightness,
          accent: accent,
        );
        final row = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(SeatLayerPickerSeatTierChoice),
                matching: find.byType(Material),
              )
              .first,
        );
        final edge = (row.shape! as RoundedRectangleBorder).side.color;
        expect(
          _contrast(edge, row.color!),
          greaterThanOrEqualTo(3),
          reason: '$accent',
        );
        if (accent == own) expect(edge, own);
      }
    });

    testWidgets('a map button that is on shows it, ${brightness.name}',
        (tester) async {
      for (final accent in <Color>[own, _yellow, _navy]) {
        await _show(
          tester,
          PickerMapDisc(
            icon: const Icon(Icons.accessible_forward_rounded),
            tooltip: 'Filters',
            onPressed: () {},
            size: 40,
            active: true,
          ),
          brightness: brightness,
          accent: accent,
        );
        final plate = tester
            .widget<AnimatedContainer>(find.byType(AnimatedContainer))
            .decoration! as ShapeDecoration;
        final glyph = IconTheme.of(
          tester.element(find.byIcon(Icons.accessible_forward_rounded)),
        ).color!;
        expect(
          _contrast(glyph, plate.color!),
          greaterThanOrEqualTo(3),
          reason: '$accent',
        );
        if (accent == own) expect(glyph, own);
      }
    });

    testWidgets('the word that removes a seat can be read, ${brightness.name}',
        (tester) async {
      await _show(
        tester,
        const SeatLayerConfirmCard(mode: SeatLayerConfirmCardMode.remove),
        brightness: brightness,
      );
      final word = find.text('Remove seat');
      final ground = tester
          .widget<Material>(
            find.ancestor(of: word, matching: find.byType(Material)).first,
          )
          .color!;
      expect(
        _contrast(tester.widget<Text>(word).style!.color!, ground),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
