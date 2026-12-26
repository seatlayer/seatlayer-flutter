// "Seats together": the seat card asks about a seat and the free ones beside
// it, and one answer is the answer for all of them.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';

import 'fake_webview_platform.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const String _focus = 'picker.setSelectionFocus';

Finder get _surface =>
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.surface'));
Finder get _count =>
    find.byKey(const ValueKey<String>('seatlayer.confirm-card.count'));

String _counted(WidgetTester tester) => tester.widget<Text>(_count).data!;

Map<String, Object?> _seat(int number, {double price = 60}) =>
    <String, Object?>{
      'id': 's$number',
      'label': 'D-$number',
      'displayLabel': 'Row D, Seat $number',
      'seatNumber': '$number',
      'rowLabel': 'D',
      'sectionLabel': 'Stalls',
      'categoryKey': 'standard',
      'price': price,
      'currency': 'EUR',
      'objectType': 'seat',
      'status': 'free',
    };

/// The event with [seats] of row D chosen, asked about together where [most] is
/// given; the first of them is the pressed one.
Map<String, Object?> _chosen(
  List<int> seats, {
  int revision = 1,
  int? most,
  Map<int, double> prices = const <int, double>{},
}) {
  final snapshot = pickerSnapshot(
    revision: revision,
    withSelection: false,
    sections: pickerSections(),
    seatViewThumb: null,
  );
  return <String, Object?>{
    ...snapshot,
    'features': <String, Object?>{'bestAvailable': true},
    'selection': <String, Object?>{
      ...snapshot['selection']! as Map<String, Object?>,
      'seats': <Object?>[
        for (final number in seats) _seat(number, price: prices[number] ?? 60),
      ],
      if (most != null)
        'together': <String, Object?>{
          'seatId': 's${seats.first}',
          'seatIds': <String>[
            for (final number in <int>[...seats]..sort()) 's$number',
          ],
          'most': most,
        },
    },
  };
}

/// A page that seats the buyer beside seat 3: 4, 5 and then 2.
class _Row {
  _Row({this.most = 4, this.capable = true}) {
    map = FakePickerMap(
      bundle: nativeChromeBundle(
        capabilities: <String>[
          'native-chrome-contract-v1',
          'viewport-insets-v1',
          if (capable) 'seats-together-v1',
        ],
        commands: const <String>[
          'picker.setThemeMode',
          'picker.setViewportInsets',
          _focus,
        ],
      ),
      handler: _answer,
    );
  }

  static const List<int> _beside = <int>[3, 4, 5, 2];

  final int most;
  final bool capable;
  late final FakePickerMap map;
  int revision = 1;

  /// What the next answers wait for, to see what the card shows meanwhile.
  final List<Future<void>> slow = <Future<void>>[];

  Future<Object?> _answer(String command, Object? payload) async {
    final args = payload is Map ? payload : const <Object?, Object?>{};
    if (command == _focus && args['seatId'] == 's3' && args['count'] != null) {
      final count = args['count']! as int;
      if (slow.isNotEmpty) await slow.removeAt(0);
      return _state(
        _chosen(
          _beside.take(count.clamp(1, most)).toList(),
          revision: ++revision,
          most: most,
        ),
      );
    }
    if (command == 'picker.removeCartLine') {
      return _state(_chosen(const <int>[], revision: ++revision));
    }
    return null;
  }

  Map<String, Object?> _state(Map<String, Object?> snapshot) =>
      <String, Object?>{'revision': revision, 'snapshot': snapshot};

  /// What the card has asked for, in order.
  List<Object?> get asked => <Object?>[
        for (final (_, payload) in map.callsTo(_focus))
          (payload! as Map<Object?, Object?>)['count'],
      ];
}

void main() {
  Future<SeatLayerPickerController> open(
    WidgetTester tester,
    _Row row, {
    Widget? child,
    SeatLayerPickerOptions options = const SeatLayerPickerOptions(),
    List<SelectedSeat>? told,
  }) async {
    useFakeWebViewPlatform();
    usePhoneSurface(tester);
    addTearDown(row.map.dispose);
    final picker = SeatLayerPickerController(mapController: row.map);
    addTearDown(picker.dispose);
    await tester.pumpWidget(
      pickerHarness(
        row.map,
        child ?? SeatLayerPickerAdaptiveLayout(onCheckout: (_) async {}),
        controller: picker,
        options: options,
        callbacks: SeatLayerPickerCallbacks(onSeatSelected: told?.add),
      ),
    );
    row.map.emit(_chosen(const <int>[]));
    await pumpToRest(tester);
    row.map.emit(_chosen(const <int>[3], revision: ++row.revision));
    await pumpToRest(tester);
    await pumpToRest(tester);
    return picker;
  }

  Future<void> press(WidgetTester tester, String name) async {
    await tester.tap(find.bySemanticsLabel(name));
    await pumpToRest(tester);
  }

  testWidgets('the card offers the seats beside the one that was pressed',
      (tester) async {
    final row = _Row();
    final picker = await open(tester, row);

    expect(row.asked, <Object?>[1]);
    expect(find.text('Seats together'), findsOneWidget);
    expect(_counted(tester), '1');
    expect(find.text('Row D, seat 3'), findsOneWidget);

    await press(tester, 'More seats');
    await press(tester, 'More seats');
    expect(row.asked, <Object?>[1, 2, 3]);
    expect(_counted(tester), '3');
    expect(find.text('Row D, seats 3 to 5'), findsOneWidget);
    expect(find.text('Add 3 seats'), findsOneWidget);
    // What they cost together, and what one of them does.
    expect(
      find.descendant(of: _surface, matching: find.text('€180')),
      findsOneWidget,
    );
    expect(find.text('€60 each'), findsOneWidget);
    // Still one question: nothing is in the cart.
    expect(picker.confirmedTicketCount, 0);
    expect(picker.unansweredSeat?.id, 's3');

    await press(tester, 'Fewer seats');
    expect(find.text('Row D, seats 3 and 4'), findsOneWidget);
  }, semanticsEnabled: true);

  testWidgets('one answer puts all of them in the cart', (tester) async {
    final row = _Row();
    final told = <SelectedSeat>[];
    final picker = await open(tester, row, told: told);
    await press(tester, 'More seats');

    await tester.tap(find.text('Add 2 seats'));
    await pumpToRest(tester);

    expect(_surface, findsNothing);
    expect(told.map((seat) => seat.label), <String>['D-3', 'D-4']);
    expect(picker.confirmedTicketCount, 2);
    // Neither is asked about again, and none is given back.
    expect(picker.unansweredSeat, isNull);
    expect(row.map.callsTo('picker.removeCartLine'), isEmpty);
    // The page is told that the question is over.
    expect(
      (row.map.callsTo(_focus).last.$2! as Map<Object?, Object?>)['seatId'],
      isNull,
    );
  }, semanticsEnabled: true);

  testWidgets('Cancel gives the pressed seat back, and the page the others',
      (tester) async {
    final row = _Row();
    final picker = await open(tester, row);
    await press(tester, 'More seats');

    await tester.tap(find.byTooltip('Cancel'));
    await pumpToRest(tester);

    expect(
      row.map.callsTo('picker.removeCartLine').map((call) => call.$2),
      <Object?>[
        <String, Object?>{'label': 'D-3'},
      ],
    );
    expect(_surface, findsNothing);
    expect(picker.confirmedTicketCount, 0);
  }, semanticsEnabled: true);

  testWidgets('the count is what the buyer pressed while the page answers',
      (tester) async {
    final row = _Row();
    final told = <SelectedSeat>[];
    await open(tester, row, told: told);
    final ready = Completer<void>();
    row.slow.add(ready.future);

    await press(tester, 'More seats');
    await press(tester, 'More seats');
    expect(_counted(tester), '3');
    expect(find.text('Row D, seat 3'), findsOneWidget);

    // An answer pressed now is for the seats that were asked for.
    await tester.tap(find.text('Add seat'));
    await tester.pump();
    expect(told, isEmpty);
    ready.complete();
    await pumpToRest(tester);
    expect(_surface, findsNothing);
    expect(told.map((seat) => seat.label), <String>['D-3', 'D-4', 'D-5']);
  }, semanticsEnabled: true);

  testWidgets('the answered card keeps its words while the page lets go',
      (tester) async {
    final row = _Row();
    final picker = await open(tester, row);
    await press(tester, 'More seats');
    await tester.tap(find.text('Add 2 seats'));
    await tester.pump();

    // The page no longer says which seats were asked about together.
    row.map.emit(_chosen(const <int>[3, 4], revision: ++row.revision));
    await tester.pump(const Duration(milliseconds: 100));
    expect(picker.confirmedTicketCount, 2);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Row D, seats 3 and 4'), findsOneWidget);
    expect(_counted(tester), '2');

    await pumpToRest(tester);
    expect(_surface, findsNothing);
  }, semanticsEnabled: true);

  testWidgets('an older answer does not change the count the buyer pressed',
      (tester) async {
    final row = _Row();
    await open(tester, row);
    final answers = <Completer<void>>[];
    Future<void> ask(String name) async {
      answers.add(Completer<void>());
      row.slow.add(answers.last.future);
      await press(tester, name);
    }

    await ask('More seats');
    await ask('More seats');
    await ask('Fewer seats');
    expect(_counted(tester), '2');
    // The same number as the first request asked for, and yet not its answer.
    for (final answer in answers) {
      answer.complete();
      await pumpToRest(tester);
      expect(_counted(tester), '2');
    }
    expect(find.text('Row D, seats 3 and 4'), findsOneWidget);
  }, semanticsEnabled: true);

  testWidgets('the count stops at what the row has, and at one',
      (tester) async {
    final row = _Row(most: 2);
    await open(tester, row);

    await press(tester, 'Fewer seats');
    expect(row.asked, <Object?>[1]);
    await press(tester, 'More seats');
    await press(tester, 'More seats');
    expect(row.asked, <Object?>[1, 2]);
    expect(_counted(tester), '2');
  }, semanticsEnabled: true);

  testWidgets('presses that come faster than the card is drawn all count',
      (tester) async {
    final row = _Row();
    await open(tester, row);

    final more = find.bySemanticsLabel('More seats');
    for (var press = 0; press < 3; press++) {
      await tester.tap(more);
    }
    expect(row.asked, <Object?>[1, 2, 3, 4]);
    // The row has no fifth seat.
    await tester.tap(more);
    expect(row.asked, <Object?>[1, 2, 3, 4]);
    await pumpToRest(tester);
    expect(_counted(tester), '4');
    expect(find.text('Add 4 seats'), findsOneWidget);

    final fewer = find.bySemanticsLabel('Fewer seats');
    for (var press = 0; press < 4; press++) {
      await tester.tap(fewer);
    }
    expect(row.asked, <Object?>[1, 2, 3, 4, 3, 2, 1]);
    await pumpToRest(tester);
    expect(_counted(tester), '1');
  }, semanticsEnabled: true);

  testWidgets('seats that cost different amounts have no price for one',
      (tester) async {
    final row = _Row();
    await open(tester, row);
    row.map.emit(
      _chosen(
        const <int>[3, 4],
        revision: 40,
        most: 4,
        prices: const <int, double>{4: 45},
      ),
    );
    await pumpToRest(tester);

    expect(
      find.descendant(of: _surface, matching: find.text('€105')),
      findsOneWidget,
    );
    expect(find.textContaining('each'), findsNothing);
  });

  testWidgets('a seat alone in its row has no such line', (tester) async {
    await open(tester, _Row(most: 1));
    expect(find.text('Seats together'), findsNothing);
    expect(find.text('Add seat'), findsOneWidget);
  });

  testWidgets('a page that cannot seat them together is not asked to',
      (tester) async {
    final row = _Row(capable: false);
    await open(tester, row);
    expect(row.asked, everyElement(isNull));
    expect(find.text('Seats together'), findsNothing);
  });

  testWidgets('an app can leave the line out', (tester) async {
    final row = _Row();
    await open(
      tester,
      row,
      options: const SeatLayerPickerOptions(
        seatCard: SeatLayerSeatCardOptions(showSeatsTogether: false),
      ),
    );
    expect(row.asked, everyElement(isNull));
    expect(find.text('Seats together'), findsNothing);
  });

  testWidgets('the plus and the minus are buttons with names', (tester) async {
    await open(tester, _Row());
    for (final (name, enabled) in <(String, bool)>[
      ('Fewer seats', false),
      ('More seats', true),
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(
          label: name,
          isButton: true,
          hasEnabledState: true,
          isEnabled: enabled,
        ),
      );
      expect(
        tester.getSize(find.bySemanticsLabel(name)).shortestSide,
        greaterThanOrEqualTo(44),
      );
    }
  }, semanticsEnabled: true);
}
