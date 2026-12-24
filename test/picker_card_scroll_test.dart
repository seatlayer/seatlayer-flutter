// A seat card short of room: its notes and ticket types scroll, the foot of the
// list shows that more follows, and the first line says what the chosen type
// costs, because the type itself may be out of view.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_card_scroll.dart';
import 'package:seatlayer/src/picker/picker_confirm_card.dart';
import 'package:seatlayer/src/picker/picker_seat_card_face.dart';
import 'package:seatlayer/src/picker/picker_seat_confirmation.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// One seat with [types] ticket types, at 10, 11, 12 and so on.
Map<String, Object?> _snapshot(int types) {
  final snapshot = pickerSnapshot();
  final selection = snapshot['selection']! as Map<String, Object?>;
  final seat =
      (selection['seats']! as List<Object?>).first! as Map<String, Object?>;
  seat['tiers'] = <Object?>[
    for (var index = 0; index < types; index++)
      <String, Object?>{
        'id': 'type-$index',
        'name': 'Type $index',
        'price': 10.0 + index,
      },
  ];
  seat['tierId'] = 'type-0';
  return snapshot;
}

/// The price on the card's first line, if it has one.
String? _price(WidgetTester tester) => tester
    .widget<PickerSeatCardHead>(find.byType(PickerSeatCardHead))
    .price
    ?.toStringAsFixed(0);

/// Whether the foot of the list is faded.
bool _fades(WidgetTester tester) =>
    tester
        .widget<CustomPaint>(
          find
              .descendant(
                of: find.byType(PickerCardScroll),
                matching: find.byType(CustomPaint),
              )
              .first,
        )
        .foregroundPainter !=
    null;

void main() {
  final cards = <String, Widget>{
    'phone': const SeatLayerConfirmCard(maxHeight: 260),
    'wide': const SeatLayerPickerSeatConfirmation(),
  };
  for (final MapEntry(key: name, value: card) in cards.entries) {
    Future<void> open(WidgetTester tester, int types) async {
      final map = FakePickerMap();
      addTearDown(map.dispose);
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(700, 390);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(pickerHarness(map, card));
      map.emit(_snapshot(types));
      await pumpToRest(tester);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    testWidgets('$name: types that all fit carry their own prices',
        (tester) async {
      await open(tester, 2);
      expect(_price(tester), isNull);
      expect(_fades(tester), isFalse);
    });

    testWidgets('$name: with types out of view the first line has the price',
        (tester) async {
      await open(tester, 9);
      expect(_price(tester), '10');
      expect(_fades(tester), isTrue);
      // The answers stay in view, whole, under the list.
      final answers = tester.getRect(find.byType(PickerCardAnswers));
      expect(answers.height, 44);
      expect(answers.bottom, lessThan(390));
      expect(
        tester.getRect(find.byType(PickerCardScroll)).bottom,
        lessThanOrEqualTo(answers.top),
      );

      // It follows the choice, also of a type found by scrolling.
      await tester.drag(find.byType(PickerCardScroll), const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 600));
      expect(_fades(tester), isFalse);
      await tester.tap(find.text('Type 8'));
      await tester.pump();
      expect(_price(tester), '18');
    });
  }
}
