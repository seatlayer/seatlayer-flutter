// Seats that their holders sell on. What a holder put up together is one
// question on the seat card, and leaves the cart together.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/picker/picker_cart_removal.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

Finder get _surface =>
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));

Finder _onCard(String words) =>
    find.descendant(of: _surface, matching: find.text(words));

Map<String, Object?> _seat(int number, List<int> soldWith) => <String, Object?>{
      'id': 's$number',
      'label': 'D-$number',
      'displayLabel': 'Row D, Seat $number',
      'seatNumber': '$number',
      'rowLabel': 'D',
      'sectionLabel': 'Stalls',
      'categoryKey': 'standard',
      'price': 45.0,
      'currency': 'EUR',
      'objectType': 'seat',
      'status': 'free',
      if (soldWith.isNotEmpty)
        'resale': <String, Object?>{
          'seatIds': <String>[for (final one in soldWith) 's$one'],
        },
    };

/// The event with [seats] chosen, each sold with [soldWith]; the first is the
/// pressed one, and its card asks about all of them where [asked].
Map<String, Object?> _chosen(
  List<int> seats, {
  List<int> soldWith = const <int>[],
  int revision = 1,
  bool asked = false,
}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: false,
    sections: pickerSections(),
    seatViewThumb: null,
  );
  return <String, Object?>{
    ...snapshot,
    'selection': <String, Object?>{
      ...snapshot['selection']! as Map<String, Object?>,
      'seats': <Object?>[for (final one in seats) _seat(one, soldWith)],
      if (asked)
        'together': <String, Object?>{
          'seatId': 's${seats.first}',
          'seatIds': <String>[for (final one in soldWith) 's$one'],
          'most': soldWith.length,
          'whole': true,
        },
    },
    'cart': <String, Object?>{
      'items': <Object?>[
        for (final one in seats)
          <String, Object?>{
            'label': 'D-$one',
            'objectId': 's$one',
            'seatId': 's$one',
            'objectType': 'seat',
            'categoryKey': 'standard',
            'sectionLabel': 'Stalls',
            'rowLabel': 'D',
            'seatNumber': '$one',
            'quantity': 1,
            'unitPrice': 45.0,
          },
      ],
      'quantity': seats.length,
      'total': 45.0 * seats.length,
      'currency': 'EUR',
    },
  };
}

void main() {
  test('the page says which seats go together', () {
    final seat = SelectedSeat.fromJson(_seat(7, <int>[7, 8]))!;
    expect(seat.resale, const SeatResale(seatIds: <String>['s7', 's8']));
    expect(SelectedSeat.fromJson(_seat(7, <int>[]))!.resale, isNull);
    final together = SeatLayerPickerSnapshot.fromJson(
      _chosen(<int>[7, 8], soldWith: <int>[7, 8], asked: true),
    )!
        .together!;
    expect(together.whole, isTrue);
    expect(together.seatIds, <String>['s7', 's8']);
  });

  Future<(FakePickerMap, SeatLayerPickerController)> open(
    WidgetTester tester, {
    Widget? child,
    List<String>? given,
  }) async {
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    final map = FakePickerMap(
      bundle: nativeChromeBundle(
        capabilities: const <String>[
          'native-chrome-contract-v1',
          'viewport-insets-v1',
          'seats-together-v1',
          'resale-together-v1',
        ],
        commands: const <String>[
          'picker.setThemeMode',
          'picker.setViewportInsets',
          'picker.setSelectionFocus',
        ],
      ),
    );
    addTearDown(map.dispose);
    final picker = SeatLayerPickerController(mapController: map);
    addTearDown(picker.dispose);
    await tester.pumpWidget(
      pickerHarness(
        map,
        child ?? SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        controller: picker,
        callbacks: SeatLayerPickerCallbacks(onSeatRemoved: given?.add),
      ),
    );
    map.emit(_chosen(const <int>[]));
    await pumpToRest(tester);
    return (map, picker);
  }

  testWidgets('the card asks about all of them, in no other number',
      (tester) async {
    final (map, picker) = await open(tester);
    map.emit(
      _chosen(<int>[7, 8], soldWith: <int>[7, 8], asked: true, revision: 2),
    );
    await pumpToRest(tester);
    await pumpToRest(tester);

    expect(_onCard('Row D, seats 7 and 8'), findsOneWidget);
    expect(_onCard('€90'), findsOneWidget);
    expect(_onCard('Resale'), findsOneWidget);
    expect(_onCard('These 2 seats are sold together.'), findsOneWidget);
    expect(find.text('Seats together'), findsNothing);

    await tester.tap(find.text('Add 2 seats'));
    await pumpToRest(tester);
    expect(_surface, findsNothing);
    expect(picker.confirmedTicketCount, 2);
    expect(picker.unansweredSeat, isNull);
  });

  testWidgets('one seat of a holder says who sells it', (tester) async {
    final (map, _) = await open(tester);
    map.emit(_chosen(<int>[7], soldWith: <int>[7], revision: 2));
    await pumpToRest(tester);
    await pumpToRest(tester);

    expect(_onCard('Row D, seat 7'), findsOneWidget);
    expect(_onCard('Resale'), findsOneWidget);
    expect(
      _onCard('The holder of this seat is selling it.'),
      findsOneWidget,
    );
  });

  testWidgets('a seat that joins the others later is not asked about again',
      (tester) async {
    final (map, picker) = await open(tester);
    map.emit(_chosen(<int>[7], soldWith: <int>[7], revision: 2));
    await pumpToRest(tester);
    await pumpToRest(tester);
    picker.markSeatAnswered('D-7');
    map.emit(_chosen(<int>[7, 8], soldWith: <int>[7, 8], revision: 3));
    await pumpToRest(tester);

    expect(picker.unansweredSeat, isNull);
    expect(picker.confirmedTicketCount, 2);
  });

  testWidgets('a second press asks to give all of them back', (tester) async {
    final given = <String>[];
    final (map, picker) = await open(tester, given: given);
    map.emit(_chosen(<int>[7, 8], soldWith: <int>[7, 8], revision: 2));
    picker.markSeatAnswered('D-7');
    await pumpToRest(tester);
    map.emitEvent('seat.retap', <String, Object?>{
      'seat': _seat(8, <int>[7, 8]),
    });
    await pumpToRest(tester);
    await pumpToRest(tester);

    expect(_onCard('Row D, seats 7 and 8'), findsOneWidget);
    expect(_onCard('Remove 2 seats'), findsOneWidget);
    expect(_onCard('These 2 seats are sold together.'), findsOneWidget);

    await tester.tap(_onCard('Remove 2 seats'));
    await pumpToRest(tester);
    expect(given, <String>['D-8', 'D-7'], reason: 'the host hears of each');
  });

  testWidgets('one cross in the cart takes both lines', (tester) async {
    final given = <String>[];
    final (map, picker) = await open(
      tester,
      child: const SeatLayerCartList(),
      given: given,
    );
    map.emit(_chosen(<int>[7, 8], soldWith: <int>[7, 8], revision: 2));
    picker.markSeatAnswered('D-7');
    await pumpToRest(tester);

    expect(
      find.textContaining('Resale These 2 seats are sold together.'),
      findsNWidgets(2),
    );
    final gate = Completer<void>();
    map.gate('picker.removeCartLine', gate);
    await tester.tap(find.byTooltip('Remove 2 seats').first);
    await tester.pump();
    final removals = seatLayerCartRemovalsOf(picker);
    expect(removals.isRemoving('D-7'), isTrue);
    expect(removals.isRemoving('D-8'), isTrue);

    gate.complete();
    await pumpToRest(tester);
    expect(given, <String>['D-7', 'D-8']);
    expect(removals.isEmpty, isTrue);
  });
}
