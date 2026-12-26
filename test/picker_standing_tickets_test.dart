// Standing tickets of one area in the cart: the same ones are one line with
// their number, and leave together.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/src/picker/picker_cart_list.dart';
import 'package:seatlayer/src/picker/picker_models.dart';
import 'package:seatlayer/src/picker/picker_options.dart';
import 'package:seatlayer/src/picker/picker_standing_tickets.dart';
import 'package:seatlayer/src/picker/picker_states.dart';
import 'package:seatlayer/src/picker/seat_layer_picker_controller.dart';

import 'picker_places_fixture.dart';
import 'picker_test_fixture.dart';
import 'picker_widget_harness.dart';

const _removal = 'picker.removeCartLine';

/// What is still in the cart, and the removals the page was asked for.
final class _Cart {
  _Cart(this.items, {this.together = true});

  List<Map<String, Object?>> items;
  final bool together;
  final Set<Object?> refused = <Object?>{};
  final List<String> told = <String>[];

  late final FakePickerMap map = FakePickerMap(
    bundle: placesBundle(linesTogether: together),
    handler: _answer,
  );

  Iterable<Object?> get asked =>
      map.callsTo(_removal).map((call) => call.$2).toList();

  Future<Object?> _answer(String command, Object? payload) async {
    if (command == _removal) {
      final ask = payload! as Map<String, Object?>;
      final gone = ask['labels'] as List<Object?>? ?? <Object?>[ask['label']];
      if (gone.any(refused.contains)) throw StateError('refused');
      items = <Map<String, Object?>>[
        for (final item in items)
          if (!gone.contains(item['label'])) item,
      ];
    }
    final revision = map.revision + 1;
    map.current = placesSnapshot(revision: revision, items: items);
    return <String, Object?>{'revision': revision, 'snapshot': map.current};
  }

  Future<void> pump(WidgetTester tester) async {
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    await tester.pumpWidget(
      pickerHarness(
        map,
        const SingleChildScrollView(child: SeatLayerCartList()),
        callbacks: SeatLayerPickerCallbacks(onSeatRemoved: told.add),
      ),
    );
    map.emit(placesSnapshot(items: items));
    await pumpToRest(tester);
  }
}

Finder _line(String value) => find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          (widget.data ?? widget.textSpan?.toPlainText())
                  ?.replaceAll('\u00a0', ' ') ==
              value,
      description: 'a line reading "$value"',
    );

SeatLayerCheckoutLineItem _item(Map<String, Object?> json) =>
    SeatLayerCheckoutLineItem.fromJson(json)!;

void main() {
  group('standing tickets in the cart', () {
    testWidgets('are one line with their number for each kind and price',
        (tester) async {
      final semantics = tester.ensureSemantics();
      final cart = _Cart(<Map<String, Object?>>[
        standingTicket(1),
        standingTicket(2),
        standingTicket(3, tierId: 'student', unitPrice: 18),
        standingTicket(4),
        seatTicket,
      ]);
      await cart.pump(tester);
      expect(_line('Dance Floor · 3 tickets · Standard'), findsOneWidget);
      expect(_line('€75'), findsOneWidget);
      expect(_line('Dance Floor · 1 ticket · Student'), findsOneWidget);
      expect(find.byTooltip('Remove 3 tickets Dance Floor'), findsOneWidget);
      expect(find.byTooltip('Remove 1 ticket Dance Floor'), findsOneWidget);
      expect(find.byType(SeatLayerCartCard), findsNWidgets(3));
      expect(
        find.bySemanticsLabel(
          RegExp('Standing, Dance Floor · 3 tickets · Standard, €75'),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('leave with one command where the page takes several lines',
        (tester) async {
      final cart = _Cart(<Map<String, Object?>>[
        standingTicket(1),
        standingTicket(2),
        seatTicket,
      ]);
      await cart.pump(tester);
      await tester.tap(find.byTooltip('Remove 2 tickets Dance Floor'));
      await pumpToRest(tester);
      const labels = <String>['__sl_ga__floor__1', '__sl_ga__floor__2'];
      expect(cart.asked, <Object?>[
        <String, Object?>{'labels': labels},
      ]);
      expect(cart.told, labels);
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
    });

    testWidgets('leave one after the other where it does not', (tester) async {
      final cart = _Cart(
        <Map<String, Object?>>[
          standingTicket(1),
          standingTicket(2),
          seatTicket,
        ],
        together: false,
      );
      await cart.pump(tester);
      await tester.tap(find.byTooltip('Remove 2 tickets Dance Floor'));
      await pumpToRest(tester);
      expect(cart.asked, <Object?>[
        <String, Object?>{'label': '__sl_ga__floor__1'},
        <String, Object?>{'label': '__sl_ga__floor__2'},
      ]);
      expect(cart.told, hasLength(2));
      expect(find.byType(SeatLayerCartCard), findsOneWidget);
    });

    testWidgets('come back with what is left where one is refused',
        (tester) async {
      final cart = _Cart(
        <Map<String, Object?>>[
          standingTicket(1),
          standingTicket(2),
          standingTicket(3),
        ],
        together: false,
      )..refused.add('__sl_ga__floor__2');
      await cart.pump(tester);
      await tester.tap(find.byTooltip('Remove 3 tickets Dance Floor'));
      await pumpToRest(tester);
      expect(_line('Dance Floor · 2 tickets · Standard'), findsOneWidget);
      expect(cart.told, <String>['__sl_ga__floor__1']);
    });

    testWidgets('stay the same card when their number changes', (tester) async {
      final cart = _Cart(<Map<String, Object?>>[
        standingTicket(1),
        standingTicket(2),
      ]);
      await cart.pump(tester);
      final before = tester.element(find.byType(SeatLayerCartCard));
      cart.map.emit(
        placesSnapshot(
          revision: 2,
          items: <Map<String, Object?>>[standingTicket(2), standingTicket(5)],
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.element(find.byType(SeatLayerCartCard)), same(before));
    });
  });

  testWidgets('the booked list says how many of them there are',
      (tester) async {
    final lines = <Object?>[
      standingTicket(1),
      standingTicket(2),
      seatTicket,
      standingTicket(3),
    ];
    final map = FakePickerMap(
      handler: (command, payload) async => <String, Object?>{
        'revision': 2,
        'snapshot': pickerSnapshot(revision: 2, holdOwner: 'host'),
        'handoff': <String, Object?>{
          'holdId': 'hold-1',
          'expiresAt': 1999999999000.0,
          'currency': 'EUR',
          'total': 100.0,
          'lineItems': lines,
        },
      },
    );
    addTearDown(map.dispose);
    usePhoneSurface(tester);
    final controller = SeatLayerPickerController(mapController: map);
    await tester.pumpWidget(
      pickerHarness(
        map,
        const SizedBox.expand(child: SeatLayerPickerBookedOverlay()),
        controller: controller,
      ),
    );
    map.emit(pickerSnapshot(holdOwner: 'host'));
    await tester.pumpAndSettle();
    await controller.checkout();
    controller.bookedByPage('hold-1');
    await tester.pumpAndSettle();
    expect(find.text('Dance Floor'), findsOneWidget);
    expect(find.text('×3'), findsOneWidget);
    expect(find.text('Row A, Seat 1'), findsOneWidget);
  });

  group('what makes standing tickets the same', () {
    test('is the area, the category, the ticket type, the price and the hold',
        () {
      final items = <SeatLayerCheckoutLineItem>[
        for (final more in <Map<String, Object?>>[
          const <String, Object?>{},
          const <String, Object?>{'label': '__sl_ga__terrace__1'},
          const <String, Object?>{'categoryKey': 'front'},
          const <String, Object?>{'tierId': 'student'},
          const <String, Object?>{'unitPrice': 20.0},
          const <String, Object?>{'held': false},
          const <String, Object?>{'label': '__sl_ga__floor__9'},
        ])
          _item(standingTicket(1, more: more)),
      ];
      expect(
        seatLayerStandingTogether(items).map((item) => item.quantity),
        <int>[2, 1, 1, 1, 1, 1],
      );
      expect(
        seatLayerStandingLabels(items.first, items),
        <String>['__sl_ga__floor__1', '__sl_ga__floor__9'],
      );
    });

    test('leaves seats alone', () {
      final seats = <SeatLayerCheckoutLineItem>[
        _item(seatTicket),
        _item(seatTicket),
      ];
      expect(seatLayerStandingTogether(seats), seats);
      expect(seatLayerStandingLabels(seats.first, seats), <String>['A-1']);
    });

    test('knows the area of a ticket that is named without its number', () {
      final booked = <SeatLayerCheckoutLineItem>[
        for (final quantity in <int>[1, 2])
          _item(
            standingTicket(
              1,
              more: <String, Object?>{'label': 'Floor', 'quantity': quantity},
            ),
          ),
      ];
      expect(seatLayerStandingTogether(booked).single.quantity, 3);
    });
  });

  test('a single line is asked for as one, and a blank label not at all',
      () async {
    final cart = _Cart(<Map<String, Object?>>[
      standingTicket(1),
      standingTicket(2),
    ]);
    final controller = SeatLayerPickerController(mapController: cart.map);
    addTearDown(cart.map.dispose);
    addTearDown(controller.dispose);
    await controller.removeCartLines(const <String>['A-1']);
    await controller.removeCartLines(const <String>['A-1', ' ']);
    await controller.removeCartLines(const <String>[]);
    expect(cart.asked, <Object?>[
      <String, Object?>{'label': 'A-1'},
      <String, Object?>{'label': 'A-1'},
    ]);
  });
}
