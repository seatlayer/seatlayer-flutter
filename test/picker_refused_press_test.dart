// A press on the map that nothing can come of: no card, nothing in the cart,
// and one toast that says why.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_places_card.dart';
import 'package:seatlayer/src/picker/picker_seat_card_primary.dart';

import 'fake_webview_platform.dart';
import 'picker_places_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _en = SeatLayerPickerStrings();

const Map<String, Object?> _floor = <String, Object?>{
  'id': 'floor',
  'label': 'GA-1',
  'displayLabel': 'Dance Floor',
  'available': 600,
  'categoryKey': 'standing',
  'currency': 'EUR',
  'price': 25.0,
};

/// Seat [number] of row A, and its line in the cart.
Map<String, Object?> _seat(int number, {bool held = false}) =>
    <String, Object?>{
      'id': 'seat-a-$number',
      'label': 'A-$number',
      'displayLabel': 'Row A, Seat $number',
      'sectionLabel': 'Gallery',
      'rowLabel': 'A',
      'seatNumber': '$number',
      'objectType': 'seat',
      'categoryKey': 'standard',
      'price': 25.0,
      'currency': 'EUR',
      'status': held ? 'held' : 'free',
      'screenPoint': <String, Object?>{'x': 200, 'y': 300},
    };

const Map<String, Object?> _table = <String, Object?>{
  'id': 'table-v6',
  'label': 'V6',
  'displayLabel': 'V6',
  'objectType': 'table',
  'bookingMode': 'variable',
  'minOccupancy': 2,
  'maxOccupancy': 6,
  'quantity': 2,
  'categoryKey': 'standard',
  'price': 25.0,
  'currency': 'EUR',
  'status': 'free',
};

/// A page that selects what is pressed, whatever the picker thinks of it, and
/// gives seats back when it is asked to.
final class _Page {
  _Page({
    this.closed = false,
    this.salesState,
    this.area = _floor,
    this.maxSelection = 10,
    this.owner,
    this.in3D = false,
    this.filter = const <String>[],
    this.line,
  });

  bool closed;
  final String? salesState;
  Map<String, Object?> area;
  final int maxSelection;

  /// Who has the hold on the seats that are `held`, if there is one.
  final String? owner;
  final bool in3D;
  final List<String> filter;
  final Map<String, Object?>? line;
  final List<Map<String, Object?>> seats = <Map<String, Object?>>[];
  final List<Map<String, Object?>> standing = <Map<String, Object?>>[];
  Completer<void>? wait;

  late final FakePickerMap map = FakePickerMap(
    bundle: placesBundle(waitingLine: true),
    handler: (command, payload) async {
      final sent = payload is Map<String, Object?> ? payload : const {};
      switch (command) {
        case 'picker.setTableQuantity' || 'picker.holdGA':
          await wait?.future;
        case 'picker.deselectObjects':
          final given = sent['objects']! as List<Object?>;
          seats.removeWhere((seat) => given.contains(seat['label']));
        case 'picker.removeCartLine':
          seats.removeWhere((seat) => seat['label'] == sent['label']);
        case 'picker.selectObjects':
          seats.add(_seat(9));
      }
      return <String, Object?>{
        'revision': map.revision + 1,
        'snapshot': map.current = snapshot(map.revision + 1),
      };
    },
  );

  late final SeatLayerPickerController controller =
      SeatLayerPickerController(mapController: map);

  Map<String, Object?> snapshot(int revision) {
    final raw = placesSnapshot(
      revision: revision,
      maxSelection: maxSelection,
      seats: seats,
      items: <Map<String, Object?>>[
        ...standing,
        for (final seat in seats)
          <String, Object?>{
            ...seatTicket,
            'lineKey': 'seat:${seat['label']}',
            'label': seat['label'],
            'objectId': seat['id'],
            'objectType': seat['objectType'],
            'seatNumber': seat['seatNumber'],
            'quantity': seat['quantity'] ?? 1,
            'held': seat['status'] == 'held',
          },
      ],
    );
    return <String, Object?>{
      ...raw,
      'line': line,
      'event': <String, Object?>{
        ...raw['event']! as Map<String, Object?>,
        'salesClosed': closed,
        'salesState': salesState,
      },
      'hold': <String, Object?>{
        'active': owner != null,
        'expiresAt': owner == null ? null : 1999999999000.0,
        'ownership': owner,
      },
      'catalog': <String, Object?>{
        ...raw['catalog']! as Map<String, Object?>,
        'gaAreas': <Object?>[area],
      },
      'map': <String, Object?>{
        ...raw['map']! as Map<String, Object?>,
        'accessibilityFilter': filter,
        if (in3D) 'buyerView': 'venue3d',
      },
    };
  }

  void tell() => map.emit(snapshot(map.revision + 1));

  Future<void> open(
    WidgetTester tester, {
    Size size = phoneSize,
    SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
  }) async {
    useFakeWebViewPlatform();
    addTearDown(map.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      pickerHarness(
        map,
        SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        controller: controller,
        options: options,
      ),
    );
    map.emit(snapshot(1));
    await pumpToRest(tester);
  }

  /// A press on [seat] on the map, up to the frame that shows it.
  Future<void> press(WidgetTester tester, Map<String, Object?> seat) async {
    seats.add(seat);
    tell();
    await tester.idle();
    await tester.pump();
  }

  Future<void> pressArea(WidgetTester tester) async {
    map.emitStandingTap(GAArea.fromJson(area)!);
    await _settle(tester);
  }

  Iterable<Object?> get givenBack => map
      .callsTo('picker.deselectObjects')
      .map((call) => (call.$2! as Map<String, Object?>)['objects']);
}

/// Long enough for a card or a toast to come in, and not for the toast to go.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 8; frame++) {
    await tester.idle();
    await tester.pump(const Duration(milliseconds: 60));
  }
}

final Finder _card = find.byKey(
  const ValueKey<String>('seatlayer.confirm-card.surface'),
);
final Finder _button = find.byType(PickerSeatCardPrimary);

void main() {
  group('while sales are closed', () {
    for (final (name, size, in3D, options)
        in <(String, Size, bool, SeatLayerPickerOptions)>[
      ('on a phone', phoneSize, false, const SeatLayerPickerOptions()),
      (
        'on a tablet',
        const Size(1180, 820),
        false,
        const SeatLayerPickerOptions(),
      ),
      ('in 3D', phoneSize, true, const SeatLayerPickerOptions()),
      (
        'without confirmation',
        phoneSize,
        false,
        const SeatLayerPickerOptions(confirmSelection: false),
      ),
      (
        'without the ready-made card',
        phoneSize,
        false,
        const SeatLayerPickerOptions(
          chrome: SeatLayerPickerChromeOptions(showConfirmCard: false),
        ),
      ),
    ]) {
      for (final (what, seat) in <(String, Map<String, Object?>)>[
        ('seat', _seat(1)),
        ('table', _table),
      ]) {
        testWidgets('a $what is given back, with the reason, $name',
            (tester) async {
          final page = _Page(closed: true, in3D: in3D);
          await page.open(tester, size: size, options: options);
          await page.press(tester, seat);
          expect(page.controller.confirmedTicketCount, 0);
          expect(page.controller.confirmedCartLines, isEmpty);
          expect(_card, findsNothing);
          await _settle(tester);
          expect(find.text(_en.salesClosedToast), findsOneWidget);
          expect(_card, findsNothing);
          expect(page.givenBack, <Object?>[
            <String>[seat['label']! as String],
          ]);
          expect(page.controller.state.selection, isEmpty);
          expect(page.map.callsTo('picker.setTableQuantity'), isEmpty);
          await pumpToRest(tester);
        });
      }

      testWidgets('a standing area has no card, $name', (tester) async {
        final page = _Page(closed: true, in3D: in3D);
        await page.open(tester, size: size, options: options);
        await page.pressArea(tester);
        expect(find.text(_en.salesClosedToast), findsOneWidget);
        expect(find.byType(PickerPlacesCard), findsNothing);
        expect(page.controller.state.generalAdmissionCandidate, isNull);
        await pumpToRest(tester);
      });
    }

    for (final (salesState, words) in <(String, String)>[
      ('ended', _en.eventEndedToast),
      // Not "just closed": it may have closed long before this press.
      ('paused', 'Seats can’t be picked: online sales have closed'),
    ]) {
      testWidgets('$salesState: the press says why', (tester) async {
        final page = _Page(closed: true, salesState: salesState);
        await page.open(tester);
        await page.press(tester, _seat(1));
        await _settle(tester);
        expect(find.text(words), findsOneWidget);
        await pumpToRest(tester);
      });
    }

    testWidgets('the reason is said once for each press', (tester) async {
      final page = _Page(closed: true);
      await page.open(tester);
      final said = <Object>[];
      final heard = page.controller.refusedPresses.listen(said.add);
      addTearDown(heard.cancel);
      await page.press(tester, _seat(1));
      page.tell();
      await _settle(tester);
      expect(said, hasLength(1));
      await page.press(tester, _seat(1));
      await _settle(tester);
      expect(said, hasLength(2));
      expect(page.givenBack, hasLength(2));
      await pumpToRest(tester);
    });

    testWidgets('what is held stays, can be paid, and leaves with its card',
        (tester) async {
      final page = _Page(closed: true, owner: 'picker')
        ..seats.add(_seat(1, held: true));
      await page.open(tester);
      expect(page.controller.canCheckout, isTrue);

      await page.press(tester, _seat(2));
      expect(page.controller.confirmedTicketCount, 1);
      await _settle(tester);
      expect(find.text(_en.salesClosedToast), findsOneWidget);
      expect(page.givenBack, <Object?>[
        <String>['A-2'],
      ]);
      expect(page.controller.confirmedTicketCount, 1);
      expect(page.controller.canCheckout, isTrue);

      page.map.emitEvent(
        'seat.retap',
        <String, Object?>{'seat': _seat(1, held: true)},
      );
      await pumpToRest(tester);
      expect(_card, findsOneWidget);
      await tester.tap(_button);
      await pumpToRest(tester);
      expect(page.seats, isEmpty);
    });

    testWidgets('what was in the cart before they closed stays',
        (tester) async {
      final page = _Page();
      await page.open(tester);
      await page.press(tester, _seat(1));
      await pumpToRest(tester);
      await tester.tap(_button);
      await pumpToRest(tester);
      page.closed = true;
      page.tell();
      await _settle(tester);
      expect(page.givenBack, isEmpty);
      expect(page.controller.confirmedTicketCount, 1);
      await pumpToRest(tester);
    });

    testWidgets('a seat that is only asked about goes when they close',
        (tester) async {
      final page = _Page();
      await page.open(tester);
      await page.press(tester, _seat(1));
      await pumpToRest(tester);
      expect(_card, findsOneWidget);
      page.closed = true;
      page.tell();
      await _settle(tester);
      expect(find.text(_en.salesClosedToast), findsOneWidget);
      expect(_card, findsNothing);
      expect(page.givenBack, <Object?>[
        <String>['A-1'],
      ]);
      await pumpToRest(tester);
    });

    testWidgets('an answer that was on its way when they closed stands',
        (tester) async {
      final page = _Page()..wait = Completer<void>();
      await page.open(tester);
      await page.press(tester, _table);
      await pumpToRest(tester);
      await tester.tap(_button);
      await tester.pump();
      page.closed = true;
      page.tell();
      await _settle(tester);
      page.wait!.complete();
      await pumpToRest(tester);
      expect(page.givenBack, isEmpty);
      expect(page.controller.confirmedTicketCount, 2);
    });

    testWidgets('a seat the app chooses is no press', (tester) async {
      final page = _Page(closed: true);
      await page.open(tester);
      await page.controller.selectObjects(<String>['A-9']);
      await pumpToRest(tester);
      expect(page.givenBack, isEmpty);
      expect(page.controller.confirmedTicketCount, 1);
    });

    testWidgets('but the waiting line says when they open, seats are chosen',
        (tester) async {
      final page = _Page(
        closed: true,
        line: const <String, Object?>{
          'button': <String, Object?>{'words': 'Opens in 12:05'},
        },
      );
      await page.open(tester);
      await page.press(tester, _seat(1));
      await _settle(tester);
      expect(_card, findsOneWidget);
      expect(page.givenBack, isEmpty);
      expect(find.text(_en.salesClosedToast), findsNothing);
      await pumpToRest(tester);
    });
  });

  group('a standing area', () {
    for (final (name, page, words) in <(String, _Page Function(), String)>[
      (
        'with nothing free',
        () => _Page(area: <String, Object?>{..._floor, 'available': 0}),
        _en.soldOutTitle,
      ),
      (
        'with too few places for a party that takes all of it',
        () => _Page(
              area: <String, Object?>{
                ..._floor,
                'bookingMode': 'whole',
                'capacity': 8,
                'available': 7,
              },
            ),
        _en.soldOutTitle,
      ),
      (
        'without a wheelchair place, where the buyer looks for one',
        () => _Page(
              filter: const <String>['wheelchair'],
              area: <String, Object?>{..._floor, 'wheelchairAvailable': 0},
            ),
        _en.soldOutTitle,
      ),
      (
        'that the order has no room for',
        () => _Page(maxSelection: 2)
          ..standing.addAll(
            <Map<String, Object?>>[standingTicket(1), standingTicket(2)],
          ),
        _en.maxTicketsForOrder(2),
      ),
      (
        'for a party that is too many for the order',
        () => _Page(
              maxSelection: 6,
              area: <String, Object?>{
                ..._floor,
                'bookingMode': 'whole',
                'capacity': 8,
                'available': 8,
              },
            ),
        _en.maxTicketsForOrder(6),
      ),
      (
        'after the checkout of the app',
        () => _Page(owner: 'host')..seats.add(_seat(1, held: true)),
        _en.holdInCheckoutTitle,
      ),
    ]) {
      testWidgets('$name says why it has no card', (tester) async {
        final it = page();
        await it.open(tester);
        await it.pressArea(tester);
        expect(find.text(words), findsOneWidget);
        expect(find.byType(PickerPlacesCard), findsNothing);
        expect(it.controller.state.generalAdmissionCandidate, isNull);
        await pumpToRest(tester);
      });
    }

    testWidgets('that sells out under its card says so, and the card goes',
        (tester) async {
      final page = _Page();
      await page.open(tester);
      await page.pressArea(tester);
      // Another number of places is no reason to go.
      page.area = <String, Object?>{..._floor, 'available': 3};
      page.tell();
      await _settle(tester);
      expect(find.byType(PickerPlacesCard), findsOneWidget);
      page.area = <String, Object?>{..._floor, 'available': 0};
      page.tell();
      await _settle(tester);
      expect(find.text(_en.soldOutTitle), findsOneWidget);
      expect(page.controller.state.generalAdmissionCandidate, isNull);
      await pumpToRest(tester);
      expect(find.byType(PickerPlacesCard), findsNothing);
    });

    testWidgets('keeps its card while the last places are being held',
        (tester) async {
      final page = _Page()..wait = Completer<void>();
      await page.open(tester);
      await page.pressArea(tester);
      await tester.tap(_button);
      await tester.pump();
      page.area = <String, Object?>{..._floor, 'available': 0};
      page.tell();
      await _settle(tester);
      expect(find.byType(PickerPlacesCard), findsOneWidget);
      page.wait!.complete();
      await _settle(tester);
      expect(find.text(_en.soldOutTitle), findsNothing);
      await pumpToRest(tester);
      expect(find.byType(PickerPlacesCard), findsNothing);
    });
  });
}
