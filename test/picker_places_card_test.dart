// The card of a standing area: the seat card with "How many tickets?" on it.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_places_card.dart';
import 'package:seatlayer/src/picker/picker_seat_card_primary.dart';
import 'package:seatlayer/src/picker/picker_spotlight_glass.dart';

import 'fake_webview_platform.dart';
import 'picker_places_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _en = SeatLayerPickerStrings();

const Map<String, Object?> _floor = <String, Object?>{
  'id': 'floor',
  'label': 'GA-1',
  'displayLabel': 'Dance Floor',
  'displayType': 'Standing area',
  'available': 600,
  'categoryKey': 'standing',
  'currency': 'EUR',
  'tiers': standingTiers,
  'wheelchairPlaces': 12,
  'wheelchairAvailable': 8,
  'entrance': 'Gate C',
};

const Map<String, Object?> _lounge = <String, Object?>{
  'id': 'lounge',
  'label': 'Lounge',
  'available': 8,
  'capacity': 8,
  'categoryKey': 'standing',
  'currency': 'EUR',
  'price': 25.0,
};

/// A picker whose page answers `picker.holdGA`, and refuses it with [refuse].
final class _Picker {
  _Picker({this.options = const SeatLayerPickerOptions(), this.refuse});

  final SeatLayerPickerOptions options;
  Object? refuse;
  final List<GAArea> confirmed = <GAArea>[];
  Completer<void>? wait;

  late final FakePickerMap map = FakePickerMap(
    bundle: placesBundle(),
    handler: (command, payload) async {
      if (command == 'picker.holdGA') {
        await wait?.future;
        if (refuse case final Object error?) throw error;
      }
      map.current = <String, Object?>{
        ...map.current,
        'revision': map.revision + 1,
      };
      return <String, Object?>{
        'revision': map.revision,
        'snapshot': map.current,
        'held': true,
      };
    },
  );

  late final SeatLayerPickerController controller =
      SeatLayerPickerController(mapController: map);

  Iterable<Object?> get held =>
      map.callsTo('picker.holdGA').map((call) => call.$2);

  Future<void> open(
    WidgetTester tester,
    Map<String, Object?> area, {
    Size size = phoneSize,
    int maxSelection = 10,
    List<Map<String, Object?>> items = const <Map<String, Object?>>[],
    bool in3D = false,
    Widget? own,
    Brightness brightness = Brightness.light,
  }) async {
    useFakeWebViewPlatform();
    addTearDown(map.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      pickerHarness(
        map,
        own ?? SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        controller: controller,
        options: options,
        platformBrightness: brightness,
      ),
    );
    final snapshot = placesSnapshot(items: items, maxSelection: maxSelection);
    map.emit(<String, Object?>{
      ...snapshot,
      'catalog': <String, Object?>{
        ...snapshot['catalog']! as Map<String, Object?>,
        'gaAreas': <Object?>[area],
      },
      if (in3D)
        'map': <String, Object?>{
          ...snapshot['map']! as Map<String, Object?>,
          'buyerView': 'venue3d',
        },
    });
    await pumpToRest(tester);
    map.emitStandingTap(GAArea.fromJson(area)!);
    await pumpToRest(tester);
  }
}

final Finder _card = find.byType(PickerPlacesCard);
final Finder _surface =
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));
final Finder _close =
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.close'));

String? _count(WidgetTester tester) => tester
    .widget<Text>(
      find.byKey(const ValueKey<String>('seatlayer.confirm-card.count')),
    )
    .data;

Future<void> _press(WidgetTester tester, String key, {int times = 1}) async {
  for (var press = 0; press < times; press++) {
    await tester.tap(find.bySemanticsLabel(key), warnIfMissed: false);
    await tester.pump();
  }
}

/// The names of the map's colours behind the card.
double _wash(WidgetTester tester) => tester
    .widgetList<ColoredBox>(
      find.descendant(
        of: find.byKey(
          const ValueKey<String>('seatlayer-picker-prompt-transition'),
        ),
        matching: find.byType(ColoredBox),
      ),
    )
    .first
    .color
    .a;

void main() {
  group('the card of a standing area', () {
    testWidgets('says what it is, and the button carries number and total',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor);
      expect(find.text('Dance Floor'), findsOneWidget);
      expect(find.text('Standing area'), findsOneWidget);
      expect(find.text(_en.howManyTickets), findsOneWidget);
      expect(find.text('600 left'), findsOneWidget);
      expect(find.textContaining('Gate C', findRichText: true), findsWidgets);
      expect(find.text('8 left'), findsOneWidget);
      expect(find.text('Add 1 ticket · €25'), findsOneWidget);

      await _press(tester, _en.moreTickets);
      expect(_count(tester), '2');
      await tester.tap(find.text('Add 2 tickets · €50'));
      await pumpToRest(tester);
      expect(picker.held, <Object?>[
        <String, Object?>{'areaId': 'floor', 'qty': 2, 'tierId': 'standard'},
      ]);
      expect(_card, findsNothing);
    });

    testWidgets('counts two presses that come before the next frame',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor);
      final more = find.bySemanticsLabel(_en.moreTickets);
      await tester.tap(more);
      await tester.tap(more);
      await tester.pump();
      expect(_count(tester), '3');
    });

    testWidgets('takes the price of the ticket type, and keeps the number',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor);
      await _press(tester, _en.moreTickets, times: 2);
      await tester.tap(find.text('Student'));
      await tester.pump();
      expect(find.text('Add 3 tickets · €54'), findsOneWidget);
      await tester.tap(find.text('Add 3 tickets · €54'));
      await pumpToRest(tester);
      expect((picker.held.single! as Map)['tierId'], 'student');
    });

    testWidgets('says why it stops at the most tickets of one order',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor, maxSelection: 2);
      expect(find.text('600 left'), findsOneWidget);
      await _press(tester, _en.moreTickets, times: 3);
      expect(_count(tester), '2');
      expect(find.text(_en.maxTicketsForOrder(2)), findsOneWidget);
      expect(find.text('600 left'), findsNothing);
    });

    testWidgets('with the limit itself, where the cart has tickets already',
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        _floor,
        maxSelection: 5,
        items: <Map<String, Object?>>[
          for (final number in <int>[1, 2, 3]) standingTicket(number),
        ],
      );
      await _press(tester, _en.moreTickets, times: 3);
      expect(_count(tester), '2');
      expect(find.text(_en.maxTicketsForOrder(5)), findsOneWidget);
    });

    testWidgets('and at the only one', (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor, maxSelection: 1);
      expect(find.text(_en.maxOneTicketForOrder), findsOneWidget);
      expect(find.bySemanticsLabel(_en.moreTickets), findsNothing);
    });

    testWidgets('speaks of guests where one party books the whole area',
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        <String, Object?>{..._lounge, 'bookingMode': 'whole'},
      );
      expect(find.text(_en.generalAdmission), findsOneWidget);
      expect(find.text('€25 per guest'), findsOneWidget);
      expect(find.text(_en.numberOfGuests), findsOneWidget);
      expect(_count(tester), '8');
      expect(find.bySemanticsLabel(_en.moreGuests), findsNothing);
      await tester.tap(find.text('Book the whole area · €200'));
      await pumpToRest(tester);
      expect((picker.held.single! as Map)['qty'], 8);
    });

    testWidgets('lets a party say how many come', (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        <String, Object?>{
          ..._lounge,
          'bookingMode': 'variable',
          'minOccupancy': 2,
          'maxOccupancy': 6,
        },
      );
      expect(find.text(_en.chooseMinMaxGuests(2, 6)), findsOneWidget);
      await _press(tester, _en.moreGuests);
      expect(find.text('Book · €75'), findsOneWidget);
    });

    testWidgets('has no price where the host shows none', (tester) async {
      final picker = _Picker(
        options: const SeatLayerPickerOptions(
          seatCard: SeatLayerSeatCardOptions(showPrice: false),
        ),
      );
      await picker.open(tester, _floor);
      expect(find.text(_en.addTickets), findsOneWidget);
      expect(
        find.descendant(of: _card, matching: find.textContaining('€')),
        findsNothing,
      );
    });

    testWidgets('stays with its number and says why it was refused',
        (tester) async {
      final semantics = tester.ensureSemantics();
      final picker = _Picker(
        refuse: const SeatLayerError.bridge(
          BridgeErrorPayload(code: 'hold_quantity_exceeded', message: 'no'),
        ),
      );
      await picker.open(tester, _floor);
      await _press(tester, _en.moreTickets);
      await tester.tap(find.text('Add 2 tickets · €50'));
      await pumpToRest(tester);
      final refused =
          find.byKey(const ValueKey<String>('seatlayer.places-card.refused'));
      expect(refused, findsOneWidget);
      final words = tester.widget<Text>(refused).data!;
      // Once, and not in the cart's own message too.
      expect(find.text(words), findsOneWidget);
      expect(
        tester.getSemantics(refused).flagsCollection.isLiveRegion,
        isTrue,
      );
      expect(_count(tester), '2');

      // A second answer goes through, and takes the message with it.
      picker.refuse = null;
      await tester.tap(find.text('Add 2 tickets · €50'));
      await pumpToRest(tester);
      expect(_card, findsNothing);
      expect(picker.held, hasLength(2));
      semantics.dispose();
    });

    testWidgets('stays with its number while the picker holds other tickets',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor);
      await _press(tester, _en.moreTickets, times: 2);
      for (final active in <bool>[true, true, false]) {
        picker.map.emit(<String, Object?>{
          ...picker.map.current,
          'revision': picker.map.revision + 1,
          'hold': <String, Object?>{
            'active': active,
            'expiresAt': active ? 1999999999000.0 : null,
            'ownership': active ? 'picker' : null,
          },
        });
        await pumpToRest(tester);
        expect(_count(tester), '3');
      }
    });

    testWidgets('sends one answer for two presses', (tester) async {
      final picker = _Picker()..wait = Completer<void>();
      await picker.open(tester, _floor);
      final answer = find.text('Add 1 ticket · €25');
      await tester.tap(answer);
      await tester.pump();
      await tester.tap(answer);
      await tester.pump();
      // Nor does a press beside the card take it away under the answer, also
      // after a snapshot about something else.
      picker.map.emit(<String, Object?>{
        ...picker.map.current,
        'revision': picker.map.revision + 1,
      });
      await tester.pump();
      await tester.tapAt(const Offset(195, 200));
      await tester.pump();
      expect(_card, findsOneWidget);
      picker.wait!.complete();
      await pumpToRest(tester);
      expect(picker.held, hasLength(1));
      expect(_card, findsNothing);
    });

    for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('its close button', (tester) => tester.tap(_close)),
      ('a press beside it', (tester) => tester.tapAt(const Offset(195, 200))),
      ('a push', (tester) => tester.fling(_surface, const Offset(0, 300), 900)),
    ]) {
      testWidgets('is put away with $name, and orders nothing', (tester) async {
        final picker = _Picker();
        await picker.open(tester, _floor);
        await leave(tester);
        await pumpToRest(tester);
        expect(_card, findsNothing);
        expect(picker.controller.state.generalAdmissionCandidate, isNull);
        expect(picker.held, isEmpty);
        expect(picker.map.callsTo('picker.removeCartLine'), isEmpty);
      });

      testWidgets('takes a refusal along with $name', (tester) async {
        final picker = _Picker(
          refuse: const SeatLayerError.bridge(
            BridgeErrorPayload(code: 'hold_quantity_exceeded', message: 'no'),
          ),
        );
        await picker.open(tester, _floor);
        await tester.tap(find.text('Add 1 ticket · €25'));
        await pumpToRest(tester);
        expect(picker.controller.state.error, isNotNull);
        await leave(tester);
        await pumpToRest(tester);
        expect(_card, findsNothing);
        expect(picker.controller.state.error, isNull);
      });
    }

    testWidgets('reads out what it is', (tester) async {
      final semantics = tester.ensureSemantics();
      final picker = _Picker();
      await picker.open(tester, _floor);
      expect(
        find.bySemanticsLabel(
          RegExp('Dance Floor · Standing area · €25'),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  group('where it stands', () {
    testWidgets('at the foot of a phone, under a veil without a clear place',
        (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor);
      final card = tester.getRect(_surface);
      expect(card.bottom, phoneSize.height);
      expect(card.width, phoneSize.width);
      expect(find.byType(PickerSpotlightVeil), findsOneWidget);
      expect(find.byType(PickerSpotlightGlass), findsNothing);
      expect(_wash(tester), greaterThan(0));
    });

    testWidgets('in the middle of a wide map, over the wash', (tester) async {
      final picker = _Picker();
      await picker.open(tester, _floor, size: const Size(1180, 820));
      final map = tester.getRect(
        find.byKey(
          const ValueKey<String>('seatlayer-picker-prompt-transition'),
        ),
      );
      final card = tester.getRect(_surface);
      expect(card.center.dx, closeTo(map.center.dx, 1));
      expect(card.center.dy, closeTo(map.center.dy, 1));
      expect(card.width, lessThan(map.width / 2));
      expect(_wash(tester), greaterThan(0));
      await tester.tapAt(map.topLeft + const Offset(30, 30));
      await pumpToRest(tester);
      expect(_card, findsNothing);
    });

    for (final size in <Size>[phoneSize, const Size(1180, 820)]) {
      testWidgets('without a wash in 3D at ${size.width.round()}',
          (tester) async {
        final picker = _Picker();
        await picker.open(tester, _floor, size: size, in3D: true);
        expect(_card, findsOneWidget);
        expect(_wash(tester), 0);
      });
    }

    testWidgets('with its button in reach at the largest text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final picker = _Picker();
      await picker.open(tester, _floor, size: const Size(320, 568));
      final answer = find.byType(PickerSeatCardPrimary);
      expect(tester.getRect(answer).bottom, lessThanOrEqualTo(568));
      await tester.tap(answer);
      await pumpToRest(tester);
      expect(picker.held, hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets("with the whole map's room for a part of the host's own",
        (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        _floor,
        own: SeatLayerPickerAdaptiveLayout(
          onCheckout: (_) async {},
          builders: SeatLayerPickerBuilders(
            generalAdmissionPrompt: (context, part) => const Column(
              children: <Widget>[Spacer(), Text('How many?')],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('How many?'), findsOneWidget);
    });

    testWidgets('at the foot of the room that a host gives it', (tester) async {
      final picker = _Picker();
      await picker.open(
        tester,
        _floor,
        own: const Stack(
          children: <Widget>[SeatLayerPickerGeneralAdmissionPrompt()],
        ),
      );
      expect(tester.getRect(_surface).bottom, greaterThan(800));
      await tester.tap(find.text('Add 1 ticket · €25'));
      await pumpToRest(tester);
      expect(_card, findsNothing);
      expect(picker.held, hasLength(1));
    });
  });

  group('goldens', () {
    for (final brightness in Brightness.values) {
      testWidgets('two standing tickets — ${brightness.name}', (tester) async {
        final picker = _Picker();
        await picker.open(
          tester,
          _floor,
          own: goldenSubject(const SeatLayerPickerGeneralAdmissionPrompt()),
          brightness: brightness,
        );
        await tester.tap(find.bySemanticsLabel(_en.moreTickets));
        await pumpToRest(tester);
        await expectGolden(tester, 'places_card_${brightness.name}');
      }, tags: goldenTag);

      testWidgets('a whole area — ${brightness.name}', (tester) async {
        final picker = _Picker();
        await picker.open(
          tester,
          <String, Object?>{..._lounge, 'bookingMode': 'whole'},
          own: goldenSubject(const SeatLayerPickerGeneralAdmissionPrompt()),
          brightness: brightness,
        );
        await expectGolden(tester, 'places_card_whole_${brightness.name}');
      }, tags: goldenTag);
    }
  }, skip: goldenSkip);
}
