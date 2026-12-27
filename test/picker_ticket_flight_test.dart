// The ticket that has just been added flies from its card to the words of the
// cart that count it, wherever the layout and the host put them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_adaptive_layout.dart';
import 'package:seatlayer/src/picker/picker_cart_bar.dart';
import 'package:seatlayer/src/picker/picker_cart_sheet.dart';
import 'package:seatlayer/src/picker/picker_motion.dart';
import 'package:seatlayer/src/picker/picker_seat_card_parts.dart';
import 'package:seatlayer/src/picker/picker_seat_card_primary.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

final Finder _chip = find.byType(PickerFlyingSeat);

/// The picker with a card up, [around] it what the host draws.
Future<SeatLayerPickerController> _open(
  WidgetTester tester, {
  required Size size,
  Widget Function(Widget picker)? around,
}) async {
  final map = FakePickerMap(bundle: nativeChromeBundle());
  addTearDown(map.dispose);
  final picker = SeatLayerPickerController(mapController: map);
  addTearDown(picker.dispose);
  useFakeWebViewPlatform();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final layout = SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {});
  await tester.pumpWidget(
    pickerHarness(map, around?.call(layout) ?? layout, controller: picker),
  );
  map.emit(pickerSnapshot(sections: pickerSections()));
  await pumpToRest(tester);
  return picker;
}

/// Presses the card's answer and waits until its ticket is on its way.
Future<void> _add(WidgetTester tester) async {
  await tester.tap(find.text('Add seat'));
  await tester.pump();
  await tester.pump(SeatLayerPickerMotion.pressSweep);
  await tester.pump();
  expect(_chip, findsOneWidget);
}

/// Where the ticket is at the very end of its flight.
Future<Offset> _landing(WidgetTester tester) async {
  await tester.pump(
    SeatLayerPickerMotion.confirmFlight - const Duration(milliseconds: 1),
  );
  return tester.getCenter(
    find.descendant(of: _chip, matching: find.byType(DecoratedBox)),
  );
}

/// How large the panel draws its total now.
double _swell(WidgetTester tester) => tester
    .widget<Transform>(
      find
          .descendant(
            of: find.descendant(
              of: find.byType(SeatLayerWideTotalLine),
              matching: find.byType(PickerCartSwell),
            ),
            matching: find.byType(Transform),
          )
          .last,
    )
    .transform
    .getMaxScaleOnAxis();

void main() {
  testWidgets('its name has no line under it', (tester) async {
    await _open(tester, size: phoneSize);
    await _add(tester);

    final name = tester.widget<RichText>(
      find.descendant(of: _chip, matching: find.byType(RichText)),
    );
    expect(name.text.style!.decoration, TextDecoration.none);
    await pumpToRest(tester);
  });

  testWidgets('on a phone it lands on the words of the cart', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    await _open(tester, size: phoneSize);
    await _add(tester);

    final words = tester.getCenter(find.byType(PickerCartBarWords));
    expect((await _landing(tester) - words).distance, lessThan(1));
    await pumpToRest(tester);
    expect(_chip, findsNothing);
  });

  testWidgets('and in a picker that is a part of the screen', (tester) async {
    // An overlay of the host's own, away from the corner of the screen.
    await _open(
      tester,
      size: const Size(460, 1000),
      around: (picker) => Padding(
        padding: const EdgeInsets.fromLTRB(50, 60, 20, 90),
        child: Overlay.wrap(child: picker),
      ),
    );
    await _add(tester);

    final words = tester.getCenter(find.byType(PickerCartBarWords));
    expect((await _landing(tester) - words).distance, lessThan(1));
    await pumpToRest(tester);
  });

  testWidgets(
      'beside a side panel the card says "Added" too, and its ticket '
      "lands on the panel's total", (tester) async {
    final picker = await _open(tester, size: const Size(1180, 820));
    final card =
        find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));

    await tester.tap(find.text('Add seat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(picker.confirmedTicketCount, 1);
    expect(card, findsOneWidget);
    expect(find.text('Added'), findsOneWidget);
    expect(_chip, findsNothing);
    // The amount is right at once, and grows only under its ticket.
    expect(_swell(tester), 1);

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(_chip, findsOneWidget);
    expect(picker.cartLanding, isTrue);
    // The amount ends the line.
    final line = tester.getRect(find.byType(SeatLayerWideTotalLine));
    final total = Offset(line.right - 28, line.center.dy);
    // Past the total is the end of the screen: it never flies there.
    final ticket = find.descendant(
      of: _chip,
      matching: find.byType(DecoratedBox),
    );
    for (var part = 0; part < 9; part += 1) {
      await tester.pump(SeatLayerPickerMotion.confirmFlight * .1);
      expect(tester.getCenter(ticket).dx, lessThan(total.dx + 1));
      expect(_swell(tester), 1);
    }
    await tester.pump(
      SeatLayerPickerMotion.confirmFlight * .1 -
          const Duration(milliseconds: 1),
    );
    expect((tester.getCenter(ticket) - total).distance, lessThan(1));
    for (var frame = 0; frame < 4; frame += 1) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(_swell(tester), greaterThan(1.1));

    await pumpToRest(tester);
    expect(_swell(tester), 1);
    expect(card, findsNothing);
    expect(_chip, findsNothing);
    expect(picker.cartLanding, isFalse);
  });

  group('the two buttons of a card', () {
    const look = 'Look around';
    const answer = 'Add table for 2';

    Future<void> pump(WidgetTester tester, double width) => tester.pumpWidget(
          pickerHarness(
            FakePickerMap(bundle: nativeChromeBundle()),
            Center(
              child: SizedBox(
                width: width,
                child: PickerCardGo(
                  look: (
                    icon: Icons.threesixty,
                    label: look,
                    name: look,
                    onPressed: () {},
                  ),
                  answerLabels: const <String>[answer, 'Added'],
                  answer: PickerSeatCardPrimary(
                    label: answer,
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        );

    /// The narrowest card that has both on one row: their words, the mark
    /// before the first, 8 points at each side of either and between them, and
    /// the card's own 16.
    Future<double> narrowest(WidgetTester tester) async {
      await pump(tester, 600);
      return tester.getSize(find.text(look)).width.ceilToDouble() +
          tester.getSize(find.text(answer)).width.ceilToDouble() +
          (15 + 7) +
          (5 * 8) +
          (2 * 16);
    }

    testWidgets('stand closer round their words before they give up the row',
        (tester) async {
      final whole = <String, Size>{};
      final width = await narrowest(tester);
      for (final words in <String>[look, answer]) {
        whole[words] = tester.getSize(find.text(words));
      }
      await pump(tester, width);

      final left = tester.getRect(find.byType(PickerCardLookButton));
      final right = tester.getRect(find.byType(PickerSeatCardPrimary));
      expect(left.top, right.top);
      expect(right.left - left.right, 8);
      // No word is cut, wrapped or drawn smaller for it.
      for (final words in <String>[look, answer]) {
        expect(tester.getSize(find.text(words)), whole[words]);
      }
    });

    testWidgets('stand under one another where they do not fit',
        (tester) async {
      final width = await narrowest(tester);
      await pump(tester, width - 1);

      final above = tester.getRect(find.byType(PickerCardLookButton));
      final under = tester.getRect(find.byType(PickerSeatCardPrimary));
      expect(under.top - above.bottom, 8);
      expect(under.width, above.width);
    });
  });
}
