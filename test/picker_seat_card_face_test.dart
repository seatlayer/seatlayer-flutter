// What the seat card says first: where the seat is, what it is called and what
// it costs, and what stands around those lines.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_seat_card_parts.dart';
import 'package:seatlayer/src/picker/picker_seat_card_words.dart';

import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

/// The card about a seat whose fields are [seat].
Map<String, Object?> _seat(Map<String, Object?> seat) {
  final snapshot = pickerSnapshot(seatViewThumb: null);
  final selection = snapshot['selection']! as Map<String, Object?>;
  ((selection['seats']! as List<Object?>).first! as Map<String, Object?>)
      .addAll(seat);
  return snapshot;
}

void main() {
  Future<void> show(
    WidgetTester tester, {
    Map<String, Object?> seat = const <String, Object?>{},
    SeatLayerSeatCardOptions card = const SeatLayerSeatCardOptions(),
    SeatLayerConfirmCardMode mode = SeatLayerConfirmCardMode.add,
  }) async {
    final map = FakePickerMap();
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerConfirmCard(mode: mode),
        options: SeatLayerPickerOptions(seatCard: card),
      ),
    );
    map.emit(_seat(seat));
    await pumpToRest(tester);
    expect(tester.takeException(), isNull);
  }

  testWidgets('a table sold whole costs its price for each guest',
      (tester) async {
    await show(
      tester,
      seat: <String, Object?>{
        'objectType': 'table',
        'bookingMode': 'whole',
        'capacity': 6,
        'quantity': 6,
        'rowLabel': 'V7',
        'seatNumber': null,
      },
    );

    expect(find.text('Table V7'), findsOneWidget);
    expect(find.text('€150'), findsOneWidget);
    expect(find.text('€25 each'), findsOneWidget);
  });

  testWidgets('a chair that is sold on its own stands at its table',
      (tester) async {
    await show(
      tester,
      seat: <String, Object?>{
        'objectType': 'table',
        'displayType': null,
        'rowLabel': '9',
        'seatNumber': '1',
      },
    );

    expect(find.text('Table 9, seat 1'), findsOneWidget);
  });

  testWidgets('the seat is the headline, and its place a small line over it',
      (tester) async {
    await show(tester);

    final place = tester.getRect(find.text('Gallery · Standard'));
    final dot = tester.getRect(find.byType(PickerCategoryDot));
    final name = tester.getRect(find.text('Row A, seat 1'));
    expect(dot.right, lessThan(place.left));
    expect(dot.center.dy, closeTo(place.center.dy, 1));
    expect(place.bottom, lessThanOrEqualTo(name.top));
    expect(name.left, dot.left);
    double size(String words) =>
        tester.widget<Text>(find.text(words)).style!.fontSize!;
    expect(size('Row A, seat 1'), greaterThan(size('Gallery · Standard')));
    expect(size('€25'), lessThanOrEqualTo(size('Row A, seat 1')));
  });

  testWidgets('a name too long for its line is smaller, and never cut',
      (tester) async {
    await show(tester, seat: <String, Object?>{
      'sectionLabel': 'Upper Grand Circle Balcony Left Wing, Stage Side',
      'rowLabel': 'Grand Circle Extension',
      'seatNumber': '114',
    });

    final name = find.text('Row Grand Circle Extension, seat 114');
    expect(tester.widget<Text>(name).style!.fontSize, 18);
    for (final words in <Finder>[name, find.textContaining('Upper Grand')]) {
      expect(
        tester.renderObject<RenderParagraph>(words).didExceedMaxLines,
        isFalse,
      );
    }
    // It breaks under itself, beside the price and not under it.
    expect(
      tester.getRect(name).right,
      lessThan(tester.getRect(find.text('€25')).left),
    );
  });

  testWidgets('without a place over it the name leaves the corner free',
      (tester) async {
    await show(
      tester,
      seat: <String, Object?>{
        'sectionLabel': null,
        'displayLabel': 'Seat 1',
        'rowLabel': 'Grand Circle Extension',
      },
      card: const SeatLayerSeatCardOptions(showCategory: false),
    );

    expect(
      tester.getRect(find.text('€25')).right,
      lessThanOrEqualTo(tester.getRect(find.byType(PickerCardClose)).left),
    );
  });

  testWidgets('a ticket in the cart says its type, and offers no other',
      (tester) async {
    await show(
      tester,
      mode: SeatLayerConfirmCardMode.remove,
      seat: <String, Object?>{
        'tierId': 'adult',
        'tiers': <Object?>[
          <String, Object?>{'id': 'adult', 'name': 'Adult', 'price': 25},
          <String, Object?>{'id': 'child', 'name': 'Child', 'price': 12},
        ],
      },
    );

    expect(find.text('Gallery · Standard · Adult'), findsOneWidget);
    expect(find.text('€25'), findsOneWidget);
    expect(find.text('Child'), findsNothing);
    expect(find.text('Remove seat'), findsOneWidget);
  });

  testWidgets('the close button is spoken as Cancel', (tester) async {
    await show(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Cancel')),
      matchesSemantics(
        label: 'Cancel',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  }, semanticsEnabled: true);

  group('an app chooses what the card says', () {
    testWidgets('without the price', (tester) async {
      await show(tester,
          card: const SeatLayerSeatCardOptions(showPrice: false));
      expect(find.textContaining('€'), findsNothing);
      expect(find.text('Row A, seat 1'), findsOneWidget);
    });

    testWidgets('without the category', (tester) async {
      await show(
        tester,
        card: const SeatLayerSeatCardOptions(showCategory: false),
      );
      expect(find.text('Gallery'), findsOneWidget);
      expect(find.textContaining('Standard'), findsNothing);
      expect(find.byType(PickerCategoryDot), findsNothing);
    });

    testWidgets('without the entrance', (tester) async {
      const seat = <String, Object?>{'entrance': 'Gate B'};
      await show(tester, seat: seat);
      expect(find.text('Entrance: Gate B'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      await show(
        tester,
        seat: seat,
        card: const SeatLayerSeatCardOptions(showEntrance: false),
      );
      expect(find.text('Entrance: Gate B'), findsNothing);
    });

    testWidgets('with two lines of its own', (tester) async {
      await show(
        tester,
        card: SeatLayerSeatCardOptions(
          text: (seat, mode) => <String>[
            'Free drink with ${seat.buyerFacingLabel}',
            '  ',
            'Show your ticket at the bar.',
            'A third line has no room.',
          ],
        ),
      );
      final first = tester.getRect(find.textContaining('Free drink with'));
      final second = tester.getRect(find.text('Show your ticket at the bar.'));
      expect(first.bottom, lessThan(second.bottom));
      expect(find.textContaining('A third line'), findsNothing);
    });

    testWidgets('and words that fail leave the card as it is', (tester) async {
      await show(
        tester,
        card: SeatLayerSeatCardOptions(
          text: (seat, mode) => throw StateError('no words today'),
        ),
      );
      expect(find.text('Row A, seat 1'), findsOneWidget);
      expect(find.text('Add seat'), findsOneWidget);
    });

    test('a line longer than the card has room for is cut', () {
      final lines = pickerOwnWords(<String>['a' * 300]);
      expect(lines.single.length, lessThanOrEqualTo(160));
      expect(lines.single, endsWith('…'));
    });
  });

  group('the numbers of several seats', () {
    String said(List<String> numbers) =>
        pickerSeatNumbers(numbers, const SeatLayerPickerStrings());

    test('are a range where the row counts in ones', () {
      expect(said(<String>['3']), '3');
      expect(said(<String>['4', '3']), '3 and 4');
      expect(said(<String>['9', '10', '11']), '9 to 11');
      expect(said(<String>['C', 'A', 'B']), 'A to C');
    });

    test('are a list where it does not', () {
      expect(said(<String>['1', '3', '5']), '1, 3, and 5');
      expect(said(<String>['2', '4', '6', '8']), '2, 4, 6, and 8');
      expect(said(<String>['12A', '12B', '14']), '12A, 12B, and 14');
    });
  });
}
