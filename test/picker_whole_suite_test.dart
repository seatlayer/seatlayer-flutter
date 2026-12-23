// A section sold as one suite: eight seats chosen by one tap, drawn as one
// card, one cart line, one count and one price.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_cart_bar.dart';
import 'package:seatlayer/src/picker/picker_cart_bar_rule.dart';
import 'package:seatlayer/src/picker/picker_cart_sheet.dart'
    show SeatLayerWideTotalLine;
import 'package:seatlayer/src/picker/picker_error_words.dart';
import 'package:seatlayer/src/picker/picker_standing_amounts.dart';

import 'page_fixture.dart';
import 'picker_widget_harness.dart';

const SeatLayerPickerStrings _english = SeatLayerPickerStrings();

const Map<String, Object?> _seat = <String, Object?>{
  'id': 'circle-c:5',
  'label': 'C-6',
  'objectId': 'circle-c',
  'objectType': 'seat',
  'sectionLabel': 'Dress Circle',
  'rowLabel': 'C',
  'seatNumber': '6',
  'categoryKey': 'stalls',
  'price': 40,
  'currency': 'EUR',
};

const Map<String, Object?> _seatLine = <String, Object?>{
  'label': 'C-6',
  'seatId': 'circle-c:5',
  'sectionLabel': 'Dress Circle',
  'rowLabel': 'C',
  'seatNumber': '6',
  'objectId': 'circle-c',
  'objectType': 'seat',
  'categoryKey': 'stalls',
  'unitPrice': 40,
  'currency': 'EUR',
  'quantity': 1,
};

/// The recorded snapshot with the suite in it or not, and one other seat or
/// not, counted as the page counts them.
Map<String, Object?> _cart({
  bool suite = true,
  bool seat = false,
  bool described = true,
  String part = 'selected',
  int revision = 1,
}) {
  final snapshot = pageFixture('page_whole_suite')[part]! as Map;
  final selection = snapshot['selection'] as Map;
  final cart = snapshot['cart'] as Map;
  return <String, Object?>{
    ...snapshot.cast<String, Object?>(),
    'revision': revision,
    'selection': <String, Object?>{
      ...selection.cast<String, Object?>(),
      'seats': <Object?>[
        if (seat) _seat,
        if (suite) ...selection['seats'] as List,
      ],
    },
    'suites': suite && described ? snapshot['suites'] : const <Object?>[],
    'cart': <String, Object?>{
      ...cart.cast<String, Object?>(),
      'items': <Object?>[
        if (seat) _seatLine,
        if (suite) ...cart['items'] as List,
      ],
      'quantity': (suite ? 8 : 0) + (seat ? 1 : 0),
      'total': (suite ? cart['total'] as num : 0) + (seat ? 40 : 0),
      'countText': !suite
          ? null
          : seat
              ? '1 suite · 9 guests'
              : cart['countText'],
    },
  };
}

/// A page that gives back the whole suite when any one of its seats goes.
FakePickerMap _page(Map<String, Object?> first) {
  late final FakePickerMap map;
  map = FakePickerMap(
    bundle: pageBundle(line: false),
    handler: (command, payload) async {
      if (command == 'picker.removeCartLine') {
        final label = (payload! as Map)['label'];
        final lines = (map.current['cart']! as Map)['items'] as List;
        final hasSeat = lines.any((line) => (line as Map)['label'] == 'C-6');
        map.current = label == 'C-6'
            ? _cart(revision: map.revision + 1, suite: lines.length > 1)
            : _cart(revision: map.revision + 1, suite: false, seat: hasSeat);
      }
      return <String, Object?>{
        'revision': map.revision,
        'snapshot': map.current,
      };
    },
  );
  map.current = first;
  return map;
}

/// The card's invitation never settles, so these are frames enough for it.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 15; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The whole picker over [map], after its first snapshot.
Future<SeatLayerPickerController> _open(
  WidgetTester tester,
  FakePickerMap map, {
  Size size = phoneSize,
}) async {
  final picker = await pumpPagePicker(tester, map, size: size);
  map.emit(map.current);
  await _settle(tester);
  return picker;
}

PickerCartBarSummary _bar(WidgetTester tester) =>
    PickerCartBarSummary.of(tester.element(find.byType(SeatLayerCartSheet)));

void main() {
  group('decoding', () {
    test('reads the suite, its seats, its lines and the count', () {
      final snapshot = SeatLayerPickerSnapshot.fromJson(_cart())!;
      final suite = snapshot.suites.single;
      expect(suite.id, 'stalls-3');
      expect(suite.name, 'Stalls D');
      expect(suite.guests, 8);
      expect(suite.guestsText, '8 guests');
      expect(suite.kindText, 'Whole suite');
      expect(suite.placeText, 'Rows D–E, seats 1–4');
      expect(suite.includedText, 'Private bar and parking');
      expect(suite.addText, 'Add suite');
      expect(suite.removeText, 'Remove suite');
      expect(suite.price, 600);
      expect(suite.currency, 'EUR');
      expect(suite.labels, hasLength(8));
      expect(suite.seatIds, hasLength(8));
      expect(snapshot.cartCountText, '1 suite · 8 guests');
      const named = SeatSuite(id: 'stalls-3', name: 'Stalls D', seats: 8);
      expect(snapshot.selection.map((seat) => seat.suite).toSet(), {named});
      expect(snapshot.cartLines.map((line) => line.suiteId).toSet(), {
        'stalls-3',
      });
    });

    test('the handoff keeps a line for each seat, each with its suite', () {
      final reply = payloadOf(pageFixture('page_whole_suite')['continue']);
      final handoff = SeatLayerCheckoutHandoff.fromJson(reply['handoff'])!;
      expect(handoff.lineItems, hasLength(8));
      for (final line in handoff.lineItems) {
        expect(line.suite!.name, 'Stalls D');
        expect(line.suiteId, 'stalls-3');
        expect(line.unitPrice, 180);
      }
    });

    test('a page without suites, or with nonsense, has none', () {
      final plain = _cart(suite: false, seat: true)..remove('suites');
      final none = SeatLayerPickerSnapshot.fromJson(plain)!;
      expect(none.suites, isEmpty);
      expect(none.cartCountText, isNull);
      expect(none.selection.single.suite, isNull);
      expect(none.cartLines.single.suiteId, isNull);

      final odd = SeatLayerPickerSnapshot.fromJson(<String, Object?>{
        ..._cart(suite: false, seat: true),
        'suites': <Object?>[
          null,
          7,
          <String, Object?>{'id': 'a'}
        ],
      })!;
      expect(odd.suites, isEmpty);
      expect(SeatSuite.fromJson('suite'), isNull);
      final bare = SeatLayerPickerSuite.fromJson(<String, Object?>{
        'id': 'a',
        'name': 'Box',
        'guests': 'many',
        'price': 'free',
        'labels': <Object?>['A-1', null, 'A-2'],
      })!;
      expect(bare.guests, 2);
      expect(bare.price, isNull);
      expect(bare.placeText, isNull);
    });
  });

  group('the seat card', () {
    testWidgets('is one for the whole suite, with its price and its words',
        (tester) async {
      final map = _page(_cart(suite: false));
      final picker = await _open(tester, map);
      map.emit(_cart(revision: 2));
      await _settle(tester);

      expect(picker.unansweredSeat!.label, 'D-1');
      final card = find.byType(SeatLayerConfirmCard);
      Finder inCard(String words) =>
          find.descendant(of: card, matching: find.text(words));
      expect(card, findsOneWidget);
      expect(inCard('Stalls D'), findsOneWidget);
      expect(inCard(_english.guestsWord.toUpperCase()), findsOneWidget);
      expect(inCard('8'), findsOneWidget);
      expect(inCard('Whole suite'), findsOneWidget);
      expect(inCard('€600'), findsOneWidget);
      expect(inCard('Rows D–E, seats 1–4'), findsOneWidget);
      expect(inCard('Private bar and parking'), findsOneWidget);
      expect(inCard(_english.seatWord.toUpperCase()), findsNothing);
      expect(inCard('€75'), findsNothing);

      await tester.tap(inCard('Add suite'));
      await _settle(tester);
      expect(find.byType(SeatLayerConfirmCard), findsNothing);
      expect(picker.unansweredSeat, isNull);
      expect(map.callsTo('picker.removeCartLine'), isEmpty);
      expect(map.callsTo('picker.setSeatTier'), isEmpty);
      expect(_bar(tester).first, '1 suite · 8 guests');
      expect(_bar(tester).total, '€600');
      expect(_bar(tester).second, 'Stalls D');
    });

    testWidgets('Cancel sends one command, and a new tap asks again',
        (tester) async {
      final map = _page(_cart(suite: false));
      await _open(tester, map);
      map.emit(_cart(revision: 2));
      await _settle(tester);
      await tester.tap(find.text(_english.cancel));
      await _settle(tester);
      expect(
        map.callsTo('picker.removeCartLine').map((call) => call.$2),
        <Object?>[
          <String, Object?>{'label': 'D-1'},
        ],
      );
      expect(find.byType(SeatLayerConfirmCard), findsNothing);
      map.emit(_cart(revision: map.revision + 1));
      await _settle(tester);
      expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
      expect(find.text('Add suite'), findsOneWidget);
    });

    testWidgets('asks once to remove it, and one command gives it back',
        (tester) async {
      final map = _page(_cart(part: 'selected'));
      final picker = await _open(tester, map);
      picker.markSeatAnswered('D-1');
      await _settle(tester);
      final seats = (_cart()['selection']! as Map)['seats'] as List;
      map.emitEvent('seat.retap', <String, Object?>{'seat': seats[5]});
      await _settle(tester);
      expect(find.byType(SeatLayerConfirmCard), findsOneWidget);
      expect(find.text('€600'), findsWidgets);
      // It is still in the cart while the card asks.
      expect(_bar(tester).first, '1 suite · 8 guests');

      await tester.tap(find.text(_english.cancel));
      await _settle(tester);
      expect(map.callsTo('picker.removeCartLine'), isEmpty);
      expect(picker.confirmedCartLines, hasLength(8));

      map.emitEvent('seat.retap', <String, Object?>{'seat': seats[5]});
      await _settle(tester);
      await tester.tap(find.text('Remove suite'));
      await _settle(tester);
      expect(map.callsTo('picker.removeCartLine'), hasLength(1));
      expect(picker.confirmedCartLines, isEmpty);
      expect(find.byType(SeatLayerConfirmCard), findsNothing);
    });

    testWidgets('names a suite the page has not described yet, with no price',
        (tester) async {
      final map = _page(_cart(suite: false));
      await _open(tester, map);
      map.emit(_cart(revision: 2, described: false));
      await _settle(tester);
      final card = find.byType(SeatLayerConfirmCard);
      expect(card, findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Stalls D')),
          findsOneWidget);
      expect(
          find.descendant(of: card, matching: find.text('8')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.textContaining('€')),
          findsNothing);
      map.emit(_cart(revision: 3));
      await _settle(tester);
      expect(card, findsOneWidget);
      expect(find.text('€600'), findsOneWidget);
    });

    testWidgets('is the same on a tablet', (tester) async {
      final map = _page(_cart(suite: false));
      await _open(tester, map, size: const Size(1100, 800));
      map.emit(_cart(revision: 2));
      await _settle(tester);
      final card = find.byType(SeatLayerPickerSeatConfirmation);
      expect(card, findsOneWidget);
      for (final words in <String>[
        'Stalls D',
        '8',
        'Whole suite',
        '€600',
        'Rows D–E, seats 1–4',
        'Private bar and parking',
        'Add suite',
      ]) {
        expect(find.descendant(of: card, matching: find.text(words)),
            findsOneWidget,
            reason: words);
      }
    });
  });

  group('while the card is open', () {
    testWidgets('the cart keeps what it had before', (tester) async {
      final map = _page(_cart(suite: false, seat: true));
      final picker = await _open(tester, map);
      picker.markSeatAnswered('C-6');
      await _settle(tester);
      expect(_bar(tester).first, _english.ticketCount(1));
      map.emit(_cart(seat: true, revision: 2));
      await _settle(tester);
      expect(picker.confirmedCartLines.map((line) => line.label), ['C-6']);
      expect(picker.confirmedTicketCount, 1);
      expect(picker.confirmedCartTotal, 40);
      expect(picker.canCheckout, isFalse);
      expect(_bar(tester).first, _english.ticketCount(1));
      expect(_bar(tester).total, '€40');

      await tester.tap(find.text('Add suite'));
      await _settle(tester);
      expect(picker.canCheckout, isTrue);
      expect(_bar(tester).first, '1 suite · 9 guests');
      expect(_bar(tester).total, '€640');
      expect(_bar(tester).second, 'Dress Circle C-6, Stalls D');
    });

    testWidgets('a seat beside a suite leaves the suite its words and price',
        (tester) async {
      final map = _page(_cart(suite: false));
      final picker = await _open(tester, map);
      map.emit(_cart(revision: 2));
      await _settle(tester);
      await tester.tap(find.text('Add suite'));
      await _settle(tester);
      map.emit(_cart(seat: true, revision: map.revision + 1));
      await _settle(tester);
      expect(picker.seatAwaitingConfirmation!.label, 'C-6');
      expect(picker.confirmedCountText, '1 suite · 8 guests');
      expect(picker.confirmedCartTotal, 600);
    });
  });

  group('the cart', () {
    Future<(FakePickerMap, SeatLayerPickerController)> pumpList(
      WidgetTester tester,
      Map<String, Object?> cart,
    ) async {
      final map = _page(cart);
      addTearDown(map.dispose);
      final picker = SeatLayerPickerController(mapController: map);
      addTearDown(picker.dispose);
      await tester.pumpWidget(
        pickerHarness(
          map,
          const Column(
            children: <Widget>[SeatLayerCartList(), SeatLayerWideTotalLine()],
          ),
          controller: picker,
        ),
      );
      map.emit(cart);
      await tester.pumpAndSettle();
      return (map, picker);
    }

    testWidgets('shows a suite as one line among the others', (tester) async {
      final (map, _) = await pumpList(tester, _cart(seat: true));
      expect(find.byType(SeatLayerCartCard), findsNWidgets(2));
      expect(find.text('Stalls D'), findsOneWidget);
      expect(find.text('8 guests · Whole suite'), findsOneWidget);
      expect(find.text('Rows D–E, seats 1–4'), findsOneWidget);
      expect(find.text('€600'), findsOneWidget);
      expect(find.text('€75'), findsNothing);
      expect(find.text('1 suite · 9 guests'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove suite Stalls D'));
      await tester.pumpAndSettle();
      expect(
        map.callsTo('picker.removeCartLine').single.$2,
        <String, Object?>{'label': 'D-1'},
      );
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(find.text(_english.ticketCount(1)), findsOneWidget);
    });

    testWidgets('one press is one command, also while the page is slow',
        (tester) async {
      final (map, _) = await pumpList(tester, _cart());
      final answer = Completer<void>();
      map.gate('picker.removeCartLine', answer);
      final remove = find.byTooltip('Remove suite Stalls D');
      await tester.tap(remove);
      await tester.pump();
      await tester.tap(remove, warnIfMissed: false);
      await tester.pump();
      answer.complete();
      await tester.pumpAndSettle();
      expect(map.callsTo('picker.removeCartLine'), hasLength(1));
      expect(find.byType(SeatLayerCartCard), findsNothing);
    });

    testWidgets('takes two lines for a long count, and cuts nothing',
        (tester) async {
      const words = '1 ganze Suite · 1 weiteres Ticket · 13 Gäste im Ganzen';
      final cart = _cart(seat: true);
      final map = _page(<String, Object?>{
        ...cart,
        'cart': <String, Object?>{
          ...cart['cart']! as Map<String, Object?>,
          'countText': words,
        },
      });
      final picker = await _open(tester, map, size: const Size(340, 720));
      picker
        ..markSeatAnswered('D-1')
        ..markSeatAnswered('C-6');
      await _settle(tester);
      final text = tester.renderObject<RenderParagraph>(find.descendant(
        of: find.byType(PickerCartBarWords),
        matching: find.text(words),
      ));
      expect(text.didExceedMaxLines, isFalse);
      expect(text.size.height, greaterThan(PickerCartBarSize.wordsLine));
    });

    testWidgets('shows a held suite, and one without a description',
        (tester) async {
      await pumpList(tester, _cart(part: 'held'));
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(find.text('€1,440'), findsNWidgets(2));
      expect(find.text('€180'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpList(tester, _cart(described: false));
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
      expect(find.text('${_english.guestsWord} 8'), findsOneWidget);
      expect(find.text('€75'), findsNothing);
    });

    test('a suite takes one ticket of the limit', () {
      const area = GAArea(id: 'floor', available: 50);
      final snapshot = SeatLayerPickerSnapshot.fromJson(_cart(seat: true))!;
      expect(
        seatLayerStandingAmounts(area, snapshot)!.maximum,
        snapshot.maxSelection - 2,
      );
    });
  });

  test('a refusal names the suite, once', () async {
    final map = FakePickerMap(
      bundle: pageBundle(line: false),
      handler: (command, payload) async => throw const SeatLayerError.bridge(
        BridgeErrorPayload(
          code: 'conflict',
          message: 'conflict',
          details: <String, Object?>{
            'status': 409,
            'conflicts': <Object?>[
              <String, Object?>{'label': 'D-1'},
              <String, Object?>{'label': 'D-2'},
            ],
          },
        ),
      ),
    );
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    map.emit(_cart());
    await pumpEventQueue();
    for (final (action, said) in <(Future<void> Function(), String)>[
      (picker.holdSelection, _english.labelNoLongerAvailable('Stalls D')),
      (
        () => picker.removeObject('D-3'),
        _english.couldNotRemoveLabel('Stalls D'),
      ),
    ]) {
      await expectLater(action(), throwsA(isA<SeatLayerError>()));
      final error = picker.state.error! as SeatLayerError;
      expect(
        pickerErrorWords(
          error,
          _english,
          failure: picker.failureFor(error),
        ).message,
        said,
      );
    }
  });

  testWidgets('the booked screen counts and lists the suite', (tester) async {
    final reply = payloadOf(pageFixture('page_whole_suite')['continue']);
    final map = FakePickerMap(
      bundle: pageBundle(line: false),
      handler: (command, payload) async => <String, Object?>{
        'revision': 2,
        'snapshot': _cart(part: 'held', revision: 2),
        if (command == 'picker.continue') 'handoff': reply['handoff'],
      },
    );
    final picker = await pumpPagePicker(tester, map);
    map.emit(_cart());
    await _settle(tester);
    picker.markSeatAnswered('D-1');
    final handoff = await picker.checkout();
    expect(handoff.lineItems, hasLength(8));
    picker.bookedByPage(handoff.holdId);
    await _settle(tester);
    final overlay = find.byType(SeatLayerPickerBookedOverlay);
    expect(
      find.descendant(
        of: overlay,
        matching: find.text('1 suite · 8 guests ${_english.confirmedAndOnWay}'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: overlay, matching: find.text('Stalls D')),
      findsOneWidget,
    );
  });
}
